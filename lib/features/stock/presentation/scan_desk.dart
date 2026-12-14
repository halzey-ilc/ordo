import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/scan_reader.dart';
import 'package:ordo/features/stock/presentation/code_scanner.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Продажа и приход — две стороны одного стола.
enum DeskSide { sale, receipt }

/// Общий каркас продажи и прихода: сверху переключатель и живая камера,
/// под ней список, внизу одна главная кнопка. Продавец учит один экран.
///
/// Пока список пуст, камера большая; с первым товаром она уступает место.
class ScanDesk extends StatefulWidget {
  const new({
    required this.side,
    required this.onClose,
    required this.onRead,
    required this.empty,
    required this.child,
    this.onSide,
    this.trailing,
    this.below,
    this.bottom,
    this.paused = false,
    this.hits = 0,
    this.hint,
    this.startOpen = true,
    super.key,
  });

  final DeskSide side;

  /// Перейти на другую сторону. `null` — переключателя нет.
  final VoidCallback? onSide;
  final VoidCallback onClose;
  final Future<void> Function(ScanRead read) onRead;

  /// В списке ещё ничего нет.
  final bool empty;

  /// Список под камерой.
  final Widget child;

  /// Кнопка справа в шапке.
  final Widget? trailing;

  /// Строка между камерой и списком: поиск или модель.
  final Widget? below;
  final Widget? bottom;
  final bool paused;
  final int hits;
  final String? hint;

  /// Камера открыта сразу.
  final bool startOpen;

  static const double _small = 210;

  @override
  State<ScanDesk> createState() => _ScanDeskState();
}

class _ScanDeskState extends State<ScanDesk> {
  late bool _open = widget.startOpen;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: OrdoColors.background,
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          _header(context),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => Column(
                children: [
                  _camera(context, box.maxHeight),
                  ?widget.below,
                  Expanded(child: widget.child),
                ],
              ),
            ),
          ),
          ?widget.bottom,
        ],
      ),
    ),
  );

  Widget _header(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = switch (widget.side) {
      DeskSide.sale => l10n.scanSale,
      DeskSide.receipt => l10n.scanReceipt,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.md,
        OrdoSpacing.xs,
        OrdoSpacing.md,
        OrdoSpacing.sm,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Align(
              alignment: Alignment.centerLeft,
              child: OrdoCircleButton(
                icon: OrdoIcons.close,
                semanticLabel: l10n.commonClose,
                onPressed: widget.onClose,
              ),
            ),
          ),
          Expanded(
            child: widget.onSide == null
                ? Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: OrdoTypography.head,
                    ),
                  )
                : OrdoSegmentedControl<DeskSide>(
                    segments: [
                      OrdoSegment(value: DeskSide.sale, label: l10n.scanSale),
                      OrdoSegment(
                        value: DeskSide.receipt,
                        label: l10n.scanReceipt,
                      ),
                    ],
                    selected: widget.side,
                    onChanged: (side) {
                      if (side == widget.side) return;
                      // Сообщение продажи приходу ни к чему.
                      ScaffoldMessenger.of(context).clearSnackBars();
                      widget.onSide!();
                    },
                  ),
          ),
          SizedBox(
            width: 88,
            child: Align(
              alignment: Alignment.centerRight,
              child: widget.trailing,
            ),
          ),
        ],
      ),
    );
  }

  Widget _camera(BuildContext context, double height) {
    final l10n = AppLocalizations.of(context);
    final size = !_open
        ? OrdoSizes.controlSmall
        : widget.empty
        ? (height * 0.58).clamp(ScanDesk._small, 420).toDouble()
        : ScanDesk._small;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.md,
        0,
        OrdoSpacing.md,
        OrdoSpacing.sm,
      ),
      child: AnimatedContainer(
        duration: OrdoMotion.of(context, OrdoMotion.sheet),
        curve: OrdoMotion.curve,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: _open ? OrdoColors.night : OrdoColors.surface,
          borderRadius: _open ? OrdoRadii.xlAll : OrdoRadii.pillAll,
        ),
        child: _open
            ? CodeScanner(
                onRead: widget.onRead,
                paused: widget.paused,
                hits: widget.hits,
                hint: widget.hint,
                onCollapse: () => setState(() => _open = false),
              )
            : Pressable(
                onPressed: () => setState(() => _open = true),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: OrdoSpacing.sm,
                  children: [
                    const Icon(
                      OrdoIcons.photoCameraOutlined,
                      size: 20,
                      color: OrdoColors.primary,
                    ),
                    Text(
                      l10n.scanOpenCamera,
                      style: OrdoTypography.label.copyWith(
                        color: OrdoColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
