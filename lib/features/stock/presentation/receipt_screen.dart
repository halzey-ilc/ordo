import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/scan_reader.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/presentation/code_scanner.dart';
import 'package:ordo/features/stock/presentation/goods_form_screen.dart';
import 'package:ordo/features/stock/presentation/photo_codes.dart';
import 'package:ordo/features/stock/presentation/receipt_review.dart';
import 'package:ordo/features/stock/presentation/receipt_widgets.dart';
import 'package:ordo/features/stock/presentation/scan_desk.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/features/stock/presentation/variant_picker.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Приход: камера сверху, принятое под ней, «Дальше» — проверка и
/// проведение одним документом. Без камеры — «Вручную».
class ReceiptScreen extends ConsumerStatefulWidget {
  const new({required this.onClose, this.onSale, this.photo, super.key});

  /// Фото накладной: его IMEI сразу попадают в приход.
  final PhotoCodes? photo;

  final VoidCallback onClose;

  /// Переключиться на продажу.
  final VoidCallback? onSale;

  @override
  ConsumerState<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends ConsumerState<ReceiptScreen> {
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
    _supplier.dispose();
    _invoice.dispose();
    super.dispose();
  }

  ReceiptViewModel get _vm => ref.read(receiptViewModelProvider.notifier);

  Future<void> _onRead(ScanRead read) async {
    final feedback = await _vm.onRead(read);
    if (feedback == null) return;
    await scanFeedback(ok: feedback != ScanFeedback.error);
  }

  Future<void> _pickModel() async {
    final variant = await showVariantPicker(context, serial: true);
    if (variant != null) _vm.setModel(variant);
  }

  /// Форма товара; код и IMEI с коробки уже вписаны.
  Future<void> _manual() async {
    final prompt = ref.read(receiptViewModelProvider).prompt;
    final line = await Navigator.of(context).push<ReceiptLine>(
      MaterialPageRoute(
        builder: (_) => GoodsFormScreen(
          model: prompt == null
              ? ref.read(receiptViewModelProvider).model
              : null,
          imei: prompt is PickModelPrompt ? prompt.imei : null,
          imei2: prompt is PickModelPrompt ? prompt.imei2 : null,
          barcode: switch (prompt) {
            PickModelPrompt(:final barcode) => barcode,
            UnknownPrompt(:final code) => code,
            _ => null,
          },
        ),
      ),
    );
    if (line == null || !mounted) return;
    final feedback = _vm.addLine(line);
    await scanFeedback(ok: feedback != ScanFeedback.error);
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
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(receiptViewModelProvider);
    final question = switch (state.prompt) {
      ErrorPrompt() || null => null,
      final prompt => prompt,
    };
    return ScanDesk(
      side: DeskSide.receipt,
      onSide: widget.onSale,
      onClose: widget.onClose,
      onRead: _onRead,
      paused: question != null,
      hits: state.count,
      hint: state.model == null
          ? null
          : l10n.receiptHintModel(state.model!.title),
      empty: state.lines.isEmpty && question == null,
      trailing: state.lines.isEmpty
          ? null
          : OrdoBadge(l10n.receiptQty(state.count), tone: OrdoBadgeTone.accent),
      bottom: _Bottom(
        count: state.count,
        onManual: _manual,
        onNext: state.lines.isEmpty
            ? null
            : () => setState(() => _reviewing = true),
      ),
      child: ReceiptList(
        state: state,
        question: question == null
            ? null
            : OrdoEntrance(
                key: ObjectKey(question),
                child: ReceiptPromptCard(
                  prompt: question,
                  onPickModel: _pickModel,
                  onCreate: _manual,
                  onDismiss: _vm.dismissPrompt,
                ),
              ),
        onDismissError: _vm.dismissPrompt,
        onRemove: _vm.removeLine,
        onQty: _vm.setQty,
      ),
    );
  }
}

/// «Вручную» и «Дальше»: других кнопок на экране нет.
class _Bottom extends StatelessWidget {
  const new({
    required this.count,
    required this.onManual,
    required this.onNext,
  });

  final int count;
  final VoidCallback onManual;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final next = onNext;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          OrdoSpacing.lg,
          OrdoSpacing.sm,
          OrdoSpacing.lg,
          OrdoSpacing.md,
        ),
        child: Row(
          spacing: OrdoSpacing.sm,
          children: [
            Expanded(
              flex: 2,
              child: OrdoButton(
                label: l10n.receiptManualEntry,
                variant: OrdoButtonVariant.tonal,
                onPressed: onManual,
              ),
            ),
            if (next != null)
              Expanded(
                flex: 3,
                child: OrdoButton(
                  label: l10n.receiptDone(count),
                  onPressed: next,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
