import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/presentation/cashier_actions.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/features/sales/presentation/sale_scan_controls.dart';
import 'package:ordo/features/sales/presentation/scan_gallery_pane.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Чем закончился сканер: вернулись к чеку, закрыли, ушли в приход.
enum ScanExit { cart, close, receipt }

/// Фото накладной уходит в приход вместе с переходом.
typedef ScanResult = ({ScanExit exit, PhotoCodes? photo});

/// Режимы сканера, листаются свайпом.
enum SaleScanMode { single, batch, window, gallery }

/// Сканер кассы во весь экран: «Один», «Пачка», «Окно», «Галерея».
/// Товар попадает в чек сразу, камера остаётся открытой для следующего.
class SaleScanScreen extends ConsumerStatefulWidget {
  const new({this.showReceipt = false, super.key});

  /// Переключатель «Продажа | Приход» в шапке.
  final bool showReceipt;

  @override
  ConsumerState<SaleScanScreen> createState() => _SaleScanScreenState();
}

class _SaleScanScreenState extends ConsumerState<SaleScanScreen> {
  SaleScanMode _mode = SaleScanMode.single;

  /// Товары, добавленные в режиме «Пачка», и сколько кодов видела камера.
  final _found = <String>[];
  int _seen = 0;

  /// Один ключ на все режимы: камера переезжает, а не перезапускается.
  final GlobalKey _cameraKey = GlobalKey();
  bool _reading = false;
  String? _galleryResult;
  PhotoCodes? _photo;
  List<PhotoImeiRow> _photoImeis = const [];

  void _setMode(SaleScanMode mode) {
    if (mode == _mode) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _mode = mode;
      _found.clear();
      _seen = 0;
    });
  }

  void _swipe(DragEndDetails details) {
    final speed = details.primaryVelocity ?? 0;
    if (speed.abs() < 200) return;
    final next = _mode.index + (speed < 0 ? 1 : -1);
    if (next < 0 || next >= SaleScanMode.values.length) return;
    _setMode(SaleScanMode.values[next]);
  }

  Future<void> _onCode(String code) async {
    final batch = _mode == SaleScanMode.batch;
    final added = await scanIntoCart(context, ref, code, quiet: batch);
    if (!added || !batch || !mounted) return;
    final line = ref
        .read(cashierViewModelProvider)
        .lines
        .lastWhere(
          (l) => l.imei == code || l.variant.barcode == code,
          orElse: () => ref.read(cashierViewModelProvider).lines.last,
        );
    final name = line.variant.productName;
    setState(() {
      if (line.imei case final imei? when imei.length > 4) {
        _found.add('$name · ···${imei.substring(imei.length - 4)}');
      } else {
        // Вторая такая же коробка увеличивает счёт, а не список.
        _found
          ..removeWhere((f) => f.startsWith('$name · ×'))
          ..add('$name · ×${line.qty}');
      }
    });
  }

  Future<void> _readImei() async {
    final found = await readImeisLive(context);
    if (found.isEmpty || !mounted) return;
    await scanIntoCart(context, ref, found.first.value);
  }

  Future<void> _pickPhoto() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _reading = true;
      _galleryResult = null;
      _photo = null;
      _photoImeis = const [];
    });
    String? result;
    try {
      final photo = await pickPhotoCodes(ImageSource.gallery);
      if (photo == null || !mounted) return;
      var added = 0;
      for (final code in photo.codes) {
        if (!mounted) return;
        if (await scanIntoCart(context, ref, code, quiet: true)) added++;
      }
      final stock = ref.read(stockRepositoryProvider);
      final rows = <PhotoImeiRow>[
        for (final imei in photo.imeis)
          (
            display: imei.display,
            onHand: switch (await stock.lookup(imei.value)) {
              UnitMatch(:final unit) => unit.status.isOnHand,
              _ => false,
            },
          ),
      ];
      if (!mounted) return;
      _photo = photo;
      _photoImeis = rows;
      result = photo.codes.isEmpty
          ? l10n.scanGalleryEmpty
          : l10n.scanGalleryResult(photo.codes.length, added);
    } on PlatformException {
      result = l10n.ocrFailed;
    } finally {
      if (mounted) {
        setState(() {
          _reading = false;
          _galleryResult = result;
        });
      }
    }
  }

  void _exit(ScanExit exit, {PhotoCodes? photo}) =>
      Navigator.of(context).pop<ScanResult>((exit: exit, photo: photo));

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(cashierViewModelProvider);
    // Шторка выбора IMEI или живое распознавание сверху: камеру отпускаем.
    final visible = ModalRoute.of(context)?.isCurrent ?? true;
    final bottom = ScanControls.height + MediaQuery.paddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: OrdoColors.night,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragEnd: _swipe,
          child: Stack(
            children: [
              // В углах тёмной плиты «Окна» виден чек, а не чернота.
              if (_mode == SaleScanMode.window)
                const Positioned.fill(
                  child: ColoredBox(color: OrdoColors.background),
                ),
              Positioned.fill(
                child: _withHeader(switch (_mode) {
                  SaleScanMode.gallery => Padding(
                    padding: EdgeInsets.only(bottom: bottom),
                    child: ScanGalleryPane(
                      reading: _reading,
                      result: _galleryResult,
                      onPick: _pickPhoto,
                      photoPath: _photo?.path,
                      imeis: _photoImeis,
                      onReceipt: widget.showReceipt
                          ? () => _exit(ScanExit.receipt, photo: _photo)
                          : null,
                    ),
                  ),
                  SaleScanMode.window => Padding(
                    padding: EdgeInsets.only(bottom: bottom),
                    child: _WindowPane(
                      state: state,
                      camera: _camera(visible),
                      onPay: () => _exit(ScanExit.cart),
                    ),
                  ),
                  _ => Stack(
                    fit: StackFit.expand,
                    children: [
                      _camera(visible),
                      Padding(
                        padding: EdgeInsets.only(bottom: bottom),
                        child: _Hint(
                          batch: _mode == SaleScanMode.batch,
                          found: _found,
                          seen: _seen,
                        ),
                      ),
                    ],
                  ),
                }),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: ScanControls(
                  solid:
                      _mode == SaleScanMode.window ||
                      _mode == SaleScanMode.gallery,
                  mode: _mode,
                  onMode: _setMode,
                  cartCount: state.lines.fold(0, (n, l) => n + l.qty),
                  onGallery: () {
                    _setMode(SaleScanMode.gallery);
                    unawaited(_pickPhoto());
                  },
                  onImei: _readImei,
                  onCart: () => _exit(ScanExit.cart),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _withHeader(Widget pane) => Stack(
    fit: StackFit.expand,
    children: [
      pane,
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: ScanHeader(
          onClose: () => _exit(ScanExit.close),
          onReceipt: widget.showReceipt ? () => _exit(ScanExit.receipt) : null,
        ),
      ),
    ],
  );

  Widget _camera(bool visible) => visible
      ? CodeScanner(
          key: _cameraKey,
          onCode: _onCode,
          batch: _mode == SaleScanMode.batch,
          onSeen: (count) => setState(() => _seen = count),
          frame: switch (_mode) {
            SaleScanMode.batch => const Size(320, 360),
            SaleScanMode.window => const Size(240, 120),
            _ => const Size(280, 220),
          },
          frameAlignment: _mode == SaleScanMode.window
              ? Alignment.center
              : const Alignment(0, -0.2),
        )
      : const ColoredBox(color: OrdoColors.night);
}

/// Подсказка под прицелом и счётчик пачки.
class _Hint extends StatelessWidget {
  const new({required this.batch, required this.found, required this.seen});

  final bool batch;
  final List<String> found;
  final int seen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IgnorePointer(
      child: Align(
        // Одиночный прицел: подпись сразу под рамкой. Рамка пачки почти
        // во весь кадр, под ней места нет.
        alignment: batch ? Alignment.bottomCenter : const Alignment(0, 0.45),
        child: Padding(
          padding: const EdgeInsets.all(OrdoSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: OrdoSpacing.sm,
            children: [
              if (batch) ScanBatchFound(names: found, seen: seen),
              Text(
                batch ? l10n.scanBatchHint : l10n.cashierAim,
                textAlign: TextAlign.center,
                style: OrdoTypography.subhead.copyWith(
                  color: OrdoColors.onGraphite,
                  // Тень держит контраст над светлой коробкой.
                  shadows: const [
                    Shadow(color: OrdoColors.night, blurRadius: 8),
                    Shadow(color: OrdoColors.night, blurRadius: 2),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «Окно»: камера сверху, чек под ней растёт на глазах.
class _WindowPane extends StatelessWidget {
  const new({required this.state, required this.camera, required this.onPay});

  final CashierState state;
  final Widget camera;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lines = state.lines.reversed.toList();
    return ColoredBox(
      color: OrdoColors.background,
      child: Column(
        children: [
          Expanded(
            flex: 5,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(OrdoRadii.xl),
              ),
              child: ColoredBox(color: OrdoColors.night, child: camera),
            ),
          ),
          Expanded(
            flex: 5,
            child: ListView(
              padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
              children: [
                OrdoSectionHeader(
                  l10n.cashierInCart(lines.fold(0, (n, l) => n + l.qty)),
                ),
                if (lines.isNotEmpty)
                  OrdoGroup(
                    children: [
                      for (final CartLine line in lines)
                        OrdoRow(
                          title: line.variant.title,
                          subtitle: line.qty > 1
                              ? l10n.cashierQty(line.qty)
                              : null,
                          trailing: Text(
                            line.total.format(),
                            style: OrdoTypography.head,
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          if (lines.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(OrdoSpacing.lg),
              child: OrdoButton(
                label: l10n.scanToPay(state.toPay.format()),
                onPressed: onPay,
              ),
            ),
        ],
      ),
    );
  }
}
