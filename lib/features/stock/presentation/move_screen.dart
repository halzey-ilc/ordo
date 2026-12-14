import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/data/stock_providers.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/stock_ops.dart';
import 'package:ordo/features/stock/presentation/code_scanner.dart';
import 'package:ordo/features/stock/presentation/stock_ops_view_model.dart';
import 'package:ordo/features/stock/presentation/stock_ops_widgets.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/features/stock/presentation/variant_picker.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Перемещение ([writeOff] = `false`) или списание: куда или почему,
/// строки сканом или из каталога, затем один документ.
class MoveScreen extends ConsumerStatefulWidget {
  const new({required this.writeOff, super.key});

  final bool writeOff;

  @override
  ConsumerState<MoveScreen> createState() => _MoveScreenState();
}

class _MoveScreenState extends ConsumerState<MoveScreen> {
  final _items = <MoveItem>[];
  final _note = TextEditingController();

  /// Для счётчика в шторке сканера: она живёт отдельно от экрана.
  final _units = ValueNotifier<int>(0);
  WorkLocation? _to;
  WriteOffReason _reason = WriteOffReason.damaged;
  var _posting = false;

  @override
  void dispose() {
    _note.dispose();
    _units.dispose();
    super.dispose();
  }

  int get _count => _items.fold(0, (sum, i) => sum + i.qty);

  void _changed() => _units.value = _count;

  /// `false` — строка уже есть (тот же телефон).
  bool _add(MoveItem item) {
    final index = _items.indexWhere((i) => i.key == item.key);
    if (index >= 0) {
      if (item.isUnit) return false;
      setState(
        () =>
            _items[index] = _items[index].withQty(_items[index].qty + item.qty),
      );
    } else {
      setState(() => _items.add(item));
    }
    _changed();
    return true;
  }

  void _setQty(int index, int qty) {
    setState(() {
      if (qty < 1) {
        _items.removeAt(index);
      } else {
        _items[index] = _items[index].withQty(qty);
      }
    });
    _changed();
  }

  Future<void> _onCode(String code) async {
    final l10n = AppLocalizations.of(context);
    final location = ref.read(currentLocationProvider);
    if (location == null) return;
    final result = await ref
        .read(stockOpsRepositoryProvider)
        .itemByCode(location.id, code);
    if (!mounted) return;
    switch (result) {
      case null:
        await scanFeedback(ok: false);
        if (mounted) opsToast(context, l10n.opsUnknownCode);
      case Err(:final failure):
        await scanFeedback(ok: false);
        if (mounted) opsToast(context, opsFailureText(l10n, failure));
      // Коробка телефона без IMEI: какой именно телефон — не понять.
      case Ok(:final value) when value.variant.isSerial && !value.isUnit:
        await scanFeedback(ok: false);
        if (mounted) opsToast(context, l10n.opsScanImei);
      case Ok(:final value):
        await scanFeedback(ok: _add(value));
    }
  }

  Future<void> _pick() async {
    final l10n = AppLocalizations.of(context);
    final location = ref.read(currentLocationProvider);
    final variant = await showVariantPicker(context);
    if (variant == null || location == null || !mounted) return;
    if (!variant.isSerial) {
      _add(MoveItem(variant: variant));
      return;
    }
    final units = await ref
        .read(stockOpsRepositoryProvider)
        .unitsAt(location.id, variant);
    if (!mounted) return;
    final free = [
      for (final u in units)
        if (!_items.any((i) => i.key == u.key)) u,
    ];
    if (free.isEmpty) {
      opsToast(context, l10n.opsNoUnits);
      return;
    }
    final unit = await showOrdoSheet<MoveItem>(
      context: context,
      backgroundColor: OrdoColors.background,
      shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(OrdoSpacing.screen),
          children: [
            OrdoGroup(
              margin: EdgeInsets.zero,
              children: [
                for (final u in free)
                  OrdoRow(
                    leading: const OrdoIconTile(OrdoIcons.smartphone),
                    title: u.imei ?? '',
                    subtitle: u.variant.title,
                    onTap: () => Navigator.of(context).pop(u),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    if (unit != null) _add(unit);
  }

  Future<void> _post() async {
    final l10n = AppLocalizations.of(context);
    final location = ref.read(currentLocationProvider);
    final to = _to;
    if (location == null || (!widget.writeOff && to == null)) return;
    final repo = ref.read(stockOpsRepositoryProvider);
    setState(() => _posting = true);
    final result = widget.writeOff
        ? await repo.writeOff(location, _reason, _items, note: _note.text)
        : await repo.sendTransfer(location, to!, _items);
    if (!mounted) return;
    setState(() => _posting = false);
    switch (result) {
      case Ok():
        opsToast(context, widget.writeOff ? l10n.opsWrittenOff : l10n.opsSent);
        Navigator.of(context).pop();
      case Err(:final failure):
        opsToast(context, opsFailureText(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final location = ref.watch(currentLocationProvider);
    final targets = [
      for (final l
          in ref.watch(orgLocationsProvider).value ?? const <WorkLocation>[])
        if (l.id != location?.id) l,
    ];
    final count = _count;
    final ready = _items.isNotEmpty && (widget.writeOff || _to != null);

    return OpsPage(
      title: widget.writeOff ? l10n.opsWriteOff : l10n.opsTransfer,
      subtitle: location == null ? null : l10n.opsFrom(location.name),
      backLabel: l10n.opsTitle,
      bottom: OrdoButton(
        label: switch ((widget.writeOff, count)) {
          (_, 0) => widget.writeOff ? l10n.opsPostWriteOff : l10n.opsSend,
          (true, _) => l10n.opsWriteOffCount(count),
          (false, _) => l10n.opsSendCount(count),
        },
        variant: widget.writeOff
            ? OrdoButtonVariant.danger
            : OrdoButtonVariant.accent,
        loading: _posting,
        onPressed: ready ? _post : null,
      ),
      children: [
        OpsSection(widget.writeOff ? l10n.opsReason : l10n.opsTo),
        OpsBox(
          child: Wrap(
            spacing: OrdoSpacing.sm,
            children: widget.writeOff
                ? [
                    for (final r in WriteOffReason.values)
                      OrdoChip(
                        label: opsReasonLabel(l10n, r),
                        selected: r == _reason,
                        onSelected: (_) => setState(() => _reason = r),
                      ),
                  ]
                : targets.isEmpty
                ? [
                    Text(
                      l10n.opsNoTargets,
                      style: OrdoTypography.subhead.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                  ]
                : [
                    for (final l in targets)
                      OrdoChip(
                        label: l.name,
                        selected: l.id == _to?.id,
                        onSelected: (_) => setState(() => _to = l),
                      ),
                  ],
          ),
        ),
        if (widget.writeOff)
          OpsBox(
            child: Padding(
              padding: const EdgeInsets.only(top: OrdoSpacing.md),
              child: OrdoTextField(controller: _note, label: l10n.opsNote),
            ),
          ),
        OpsSection(l10n.opsItemsSection(count)),
        OpsBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OrdoButton(
                label: l10n.opsScan,
                icon: OrdoIcons.photoCameraOutlined,
                variant: OrdoButtonVariant.tonal,
                onPressed: () =>
                    showOpsScanner(context, onCode: _onCode, count: _units),
              ),
              const SizedBox(height: OrdoSpacing.sm),
              OrdoButton(
                label: l10n.opsPick,
                icon: OrdoIcons.search,
                variant: OrdoButtonVariant.plain,
                onPressed: _pick,
              ),
            ],
          ),
        ),
        OpsBox(
          child: Padding(
            padding: const EdgeInsets.only(top: OrdoSpacing.md),
            child: _items.isEmpty
                ? Text(
                    l10n.opsEmpty,
                    textAlign: TextAlign.center,
                    style: OrdoTypography.subhead.copyWith(
                      color: OrdoColors.muted,
                    ),
                  )
                : OrdoGroup(
                    margin: EdgeInsets.zero,
                    children: [
                      for (final (index, item) in _items.indexed)
                        OrdoRow(
                          key: ValueKey(item.key),
                          leading: OrdoIconTile(
                            item.isUnit
                                ? OrdoIcons.smartphone
                                : OrdoIcons.inventory2Outlined,
                          ),
                          title: item.variant.title,
                          subtitle: item.imei == null
                              ? null
                              : opsImeiTail(l10n, item.imei!),
                          trailing: item.isUnit
                              ? TextButton(
                                  onPressed: () => _setQty(index, 0),
                                  child: Text(l10n.receiptRemove),
                                )
                              : OpsQtyStepper(
                                  value: item.qty,
                                  onChanged: (v) => _setQty(index, v),
                                ),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
