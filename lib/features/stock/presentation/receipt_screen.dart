import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/presentation/code_scanner.dart';
import 'package:ordo/features/stock/presentation/photo_codes.dart';
import 'package:ordo/features/stock/presentation/receipt_camera.dart';
import 'package:ordo/features/stock/presentation/receipt_review.dart';
import 'package:ordo/features/stock/presentation/receipt_widgets.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/features/stock/presentation/variant_picker.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Приход в два шага: сканер пачкой (F-04), затем проверка и проведение
/// одним документом (F-05).
class ReceiptScreen extends ConsumerStatefulWidget {
  const new({
    required this.onClose,
    required this.onCreateProduct,
    this.photo,
    super.key,
  });

  /// Фото накладной из сканера: его IMEI сразу попадают в приход.
  final PhotoCodes? photo;

  final VoidCallback onClose;

  /// Код не найден: открыть создание товара.
  final ValueChanged<String> onCreateProduct;

  @override
  ConsumerState<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends ConsumerState<ReceiptScreen> {
  final _cost = TextEditingController();
  final _supplier = TextEditingController();
  final _invoice = TextEditingController();
  var _reviewing = false;

  @override
  void initState() {
    super.initState();
    if (widget.photo case final photo?) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(_import(photo)),
      );
    }
  }

  Future<void> _import(PhotoCodes photo) async {
    final (:added, :skipped) = await _vm.importPhoto(photo);
    if (!mounted || (added == 0 && skipped == 0)) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context).receiptImported(added, skipped),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _cost.dispose();
    _supplier.dispose();
    _invoice.dispose();
    super.dispose();
  }

  ReceiptViewModel get _vm => ref.read(receiptViewModelProvider.notifier);

  Future<void> _onCode(String code) async {
    final feedback = await _vm.onCode(code);
    await scanFeedback(ok: feedback != ScanFeedback.error);
  }

  Future<void> _onImeis(List<Imei> imeis) async {
    final feedback = await _vm.onImeis(imeis);
    await scanFeedback(ok: feedback != ScanFeedback.error);
  }

  Future<void> _pickModel() async {
    final variant = await showVariantPicker(context, serial: true);
    if (variant != null) _vm.setModel(variant);
  }

  Future<void> _manual() async {
    final imei = ref.read(receiptViewModelProvider).mode == ScanMode.imei;
    final code = await showManualCodeSheet(context, imei: imei);
    if (code != null && code.isNotEmpty) await _onCode(code);
  }

  Future<void> _post() async {
    final l10n = AppLocalizations.of(context);
    final count = ref.read(receiptViewModelProvider).count;
    String? text(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final result = await _vm.post(
      supplier: text(_supplier),
      invoice: text(_invoice),
    );
    if (!mounted) return;
    final message = switch (result.failureOrNull) {
      null => l10n.receiptPosted(count),
      ImeiInStock(:final imei) => l10n.receiptErrorImeiInStock(imei.display),
      SerialNeedsImei() => l10n.receiptErrorNeedsImei,
      NoWorkLocation() => l10n.receiptErrorNoLocation,
      ReceiptEmpty() => l10n.receiptErrorEmpty,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
    if (result.isOk) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reviewing) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) setState(() => _reviewing = false);
        },
        child: ReceiptReview(
          supplier: _supplier,
          invoice: _invoice,
          onBack: () => setState(() => _reviewing = false),
          onPost: _post,
        ),
      );
    }
    // Фон тёмный: значки строки состояния светлые, иначе их не видно.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Builder(builder: _scanner),
    );
  }

  Widget _scanner(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(receiptViewModelProvider);
    final cardPrompt = switch (state.prompt) {
      ErrorPrompt() || null => null,
      final prompt => prompt,
    };
    return Scaffold(
      backgroundColor: OrdoColors.night,
      body: Column(
        children: [
          Expanded(
            flex: 5,
            child: ReceiptCamera(
              count: state.count,
              mode: state.mode,
              paused: cardPrompt != null,
              justAdded: state.lastAdded != null && state.prompt == null,
              onClose: widget.onClose,
              onMode: _vm.setMode,
              onCode: _onCode,
              onImeis: _onImeis,
            ),
          ),
          Expanded(
            flex: 6,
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
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(
                          OrdoSpacing.screen,
                          OrdoSpacing.lg,
                          OrdoSpacing.screen,
                          OrdoSpacing.sm,
                        ),
                        children: [
                          _SheetHeader(
                            mode: state.mode,
                            model: state.model,
                            onPickModel: _pickModel,
                          ),
                          const SizedBox(height: OrdoSpacing.md),
                          if (cardPrompt != null)
                            ReceiptPromptCard(
                              prompt: cardPrompt,
                              cost: _cost,
                              onPickModel: _pickModel,
                              onCreateProduct: widget.onCreateProduct,
                            )
                          else
                            _ScannedList(
                              lines: state.lines,
                              error: state.prompt is ErrorPrompt
                                  ? state.prompt! as ErrorPrompt
                                  : null,
                              onDismissError: _vm.dismissPrompt,
                              onRemove: _vm.removeLine,
                            ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        OrdoSpacing.screen,
                        OrdoSpacing.sm,
                        OrdoSpacing.screen,
                        OrdoSpacing.lg,
                      ),
                      child: Row(
                        children: [
                          OrdoButton(
                            label: l10n.receiptManualEntry,
                            variant: OrdoButtonVariant.tonal,
                            expand: false,
                            onPressed: _manual,
                          ),
                          const SizedBox(width: OrdoSpacing.md - 2),
                          Expanded(
                            child: OrdoButton(
                              label: l10n.receiptDone(state.count),
                              onPressed: state.lines.isEmpty
                                  ? null
                                  : () => setState(() => _reviewing = true),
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
    );
  }
}

/// «Приход по IMEI · iPhone 15 128 ГБ». Модель — кнопка: сменить серию.
class _SheetHeader extends StatelessWidget {
  const new({
    required this.mode,
    required this.model,
    required this.onPickModel,
  });

  final ScanMode mode;
  final StockVariant? model;
  final VoidCallback onPickModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final model = this.model;
    return Row(
      children: [
        Text(
          mode == ScanMode.imei ? l10n.receiptTitleImei : l10n.receiptTitle,
          style: OrdoTypography.title2,
        ),
        const SizedBox(width: OrdoSpacing.sm),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onPickModel,
              child: Text(
                model?.title ?? l10n.receiptPickModel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Последние принятые штуки, новые сверху, и строка ошибки над ними.
class _ScannedList extends StatelessWidget {
  const new({
    required this.lines,
    required this.error,
    required this.onDismissError,
    required this.onRemove,
  });

  final List<ReceiptLine> lines;
  final ErrorPrompt? error;
  final VoidCallback onDismissError;
  final ValueChanged<int> onRemove;

  /// Сколько строк видно без прокрутки: остальное — на проверке.
  static const _visible = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = this.error;
    final recent = [
      for (
        var i = lines.length - 1;
        i >= 0 && i >= lines.length - _visible;
        i--
      )
        i,
    ];
    if (error == null && recent.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: OrdoSpacing.xl),
        child: Text(
          l10n.receiptEmptyHint,
          textAlign: TextAlign.center,
          style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
        ),
      );
    }
    final hidden = lines.length - recent.length;
    return Column(
      children: [
        OrdoGroup(
          margin: EdgeInsets.zero,
          children: [
            if (error != null)
              ReceiptErrorRow(error: error, onDismiss: onDismissError),
            for (final index in recent)
              ReceiptScannedRow(
                key: ObjectKey(lines[index]),
                line: lines[index],
                onRemove: () => onRemove(index),
              ),
          ],
        ),
        if (hidden > 0)
          Padding(
            padding: const EdgeInsets.only(top: OrdoSpacing.sm),
            child: Text(
              l10n.receiptMore(hidden),
              style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
            ),
          ),
      ],
    );
  }
}
