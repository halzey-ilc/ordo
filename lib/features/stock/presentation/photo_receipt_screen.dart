import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show ImageSource;
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/money/money_input.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/presentation/photo_codes.dart';
import 'package:ordo/features/stock/presentation/photo_receipt_fields.dart';
import 'package:ordo/features/stock/presentation/photo_receipt_view_model.dart';
import 'package:ordo/features/stock/presentation/variant_picker.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Приход по фото коробки: модель, память, цвет и IMEI вписывает телефон,
/// человек проверяет и добавляет закупку.
class PhotoReceiptScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<PhotoReceiptScreen> createState() => _PhotoReceiptScreenState();
}

class _PhotoReceiptScreenState extends ConsumerState<PhotoReceiptScreen> {
  final _cost = TextEditingController();

  @override
  void dispose() {
    _cost.dispose();
    super.dispose();
  }

  PhotoReceiptViewModel get _vm =>
      ref.read(photoReceiptViewModelProvider.notifier);

  Money? get _price => parseAmount(_cost.text, Currency.kgs);

  Future<void> _take(ImageSource source) async {
    try {
      await _vm.read(() => pickPhotoCodes(source));
    } on PlatformException {
      if (mounted) _say(AppLocalizations.of(context).ocrFailed);
    }
  }

  void _next() {
    _vm.next(cost: _price);
    _cost.clear();
    unawaited(_take(ImageSource.camera));
  }

  Future<void> _post() async {
    final l10n = AppLocalizations.of(context);
    final result = await _vm.post(cost: _price);
    if (!mounted) return;
    _say(switch (result) {
      Ok(:final value) => l10n.receiptPosted(value),
      Err(failure: ImeiInStock(:final imei)) => l10n.receiptErrorImeiInStock(
        imei.display,
      ),
      Err(failure: SerialNeedsImei()) => l10n.receiptErrorNeedsImei,
      Err(failure: NoWorkLocation()) => l10n.receiptErrorNoLocation,
      Err(failure: ReceiptEmpty()) => l10n.receiptErrorEmpty,
    });
    if (result.isOk) Navigator.of(context).pop();
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _pick() async {
    final variant = await showVariantPicker(context, serial: true);
    if (variant != null) _vm.setVariant(variant);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(photoReceiptViewModelProvider);
    final photo = state.photoPath;
    final count = state.ready.length + (state.isComplete ? 1 : 0);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: OrdoColors.night,
        body: Column(
          children: [
            Expanded(
              flex: 2,
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  if (photo == null)
                    const Icon(
                      OrdoIcons.documentScannerOutlined,
                      size: 72,
                      color: OrdoColors.mutedOnDark,
                    )
                  else
                    // Снимок заходит под скруглённый край листа.
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 0,
                      bottom: -OrdoRadii.xl,
                      child: PhotoWithMarks(path: photo, marks: state.marks),
                    ),
                  _PhotoBar(
                    retake: photo == null || state.busy
                        ? null
                        : () => _take(ImageSource.camera),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 5,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: OrdoColors.background,
                  borderRadius: OrdoRadii.sheetTop,
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      Expanded(
                        child: photo == null
                            ? _Empty(ready: state.ready.length)
                            : PhotoReceiptFields(
                                state: state,
                                cost: _cost,
                                onPick: _pick,
                              ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(OrdoSpacing.lg),
                        child: photo == null
                            ? Column(
                                spacing: OrdoSpacing.sm,
                                children: [
                                  OrdoButton(
                                    label: l10n.photoReceiptTake,
                                    loading: state.busy,
                                    onPressed: () => _take(ImageSource.camera),
                                  ),
                                  OrdoButton.secondary(
                                    label: l10n.photoReceiptGallery,
                                    onPressed: state.busy
                                        ? null
                                        : () => _take(ImageSource.gallery),
                                  ),
                                  if (count > 0)
                                    OrdoButton.secondary(
                                      label: l10n.photoReceiptPostCount(count),
                                      onPressed: state.busy ? null : _post,
                                    ),
                                ],
                              )
                            : Row(
                                spacing: OrdoSpacing.sm,
                                children: [
                                  Expanded(
                                    child: OrdoButton.secondary(
                                      label: l10n.photoReceiptMore,
                                      onPressed: state.isComplete && !state.busy
                                          ? _next
                                          : null,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: OrdoButton(
                                      label: count > 1
                                          ? l10n.photoReceiptPostCount(count)
                                          : l10n.photoReceiptPost,
                                      loading: state.busy,
                                      onPressed: state.isComplete
                                          ? _post
                                          : null,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoBar extends StatelessWidget {
  const new({required this.retake});

  final VoidCallback? retake;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: OrdoSpacing.lg,
          vertical: OrdoSpacing.sm,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OrdoCircleButton(
              dark: true,
              icon: OrdoIcons.chevronLeft,
              semanticLabel: MaterialLocalizations.of(context)
                  .backButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            if (retake != null)
              OrdoButton.small(
                label: AppLocalizations.of(context).photoReceiptRetake,
                onPressed: retake,
              ),
          ],
        ),
      ),
    ),
  );
}

class _Empty extends StatelessWidget {
  const new({required this.ready});

  final int ready;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(OrdoSpacing.xl),
      children: [
        Text(l10n.photoReceiptTitle, style: OrdoTypography.title1),
        const SizedBox(height: OrdoSpacing.sm),
        Text(
          l10n.photoReceiptEmpty,
          style: OrdoTypography.callout.copyWith(color: OrdoColors.muted),
        ),
      ],
    );
  }
}
