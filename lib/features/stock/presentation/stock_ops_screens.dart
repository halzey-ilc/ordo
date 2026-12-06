import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/data/stock_providers.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/stock_ops.dart';
import 'package:ordo/features/stock/presentation/code_scanner.dart';
import 'package:ordo/features/stock/presentation/imei_ocr.dart';
import 'package:ordo/features/stock/presentation/stock_ops_view_model.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/features/stock/presentation/variant_picker.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

void _toast(BuildContext context, String text) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(text)));

String _failureText(AppLocalizations l10n, StockOpsFailure failure) =>
    switch (failure) {
      OpsEmpty() => l10n.opsEmpty,
      OpsSameLocation() => l10n.opsSameLocation,
      OpsUnitNotHere() => l10n.opsUnitNotHere,
      OpsNotAllowed() => l10n.opsNotAllowed,
    };

String _reasonLabel(AppLocalizations l10n, WriteOffReason reason) =>
    switch (reason) {
      WriteOffReason.damaged => l10n.opsReasonDamaged,
      WriteOffReason.defective => l10n.opsReasonDefective,
      WriteOffReason.lost => l10n.opsReasonLost,
      WriteOffReason.personalUse => l10n.opsReasonPersonal,
      WriteOffReason.other => l10n.opsReasonOther,
    };

Scaffold _page(String title, Widget body, {Widget? bottom}) => Scaffold(
  backgroundColor: OrdoColors.background,
  appBar: AppBar(
    backgroundColor: OrdoColors.background,
    title: Text(title, style: OrdoTypography.title),
  ),
  body: body,
  bottomNavigationBar: bottom == null
      ? null
      : SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(OrdoSpacing.screen),
            child: bottom,
          ),
        ),
);

/// Камера на полэкрана: сканы идут серией, лист не закрывается.
Future<void> _scanSheet(
  BuildContext context,
  Future<void> Function(String code) onCode,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: OrdoColors.graphite,
  builder: (context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * 0.6,
    child: Stack(
      fit: StackFit.expand,
      children: [
        CodeScanner(onCode: onCode),
        Positioned(
          top: OrdoSpacing.sm,
          left: OrdoSpacing.sm,
          child: OcrImeiButton(
            dark: true,
            onImeis: (found) => onCode(found.first.value),
          ),
        ),
        Positioned(
          top: OrdoSpacing.sm,
          right: OrdoSpacing.sm,
          child: IconButton(
            tooltip: AppLocalizations.of(context).commonClose,
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close, color: OrdoColors.onGraphite),
          ),
        ),
      ],
    ),
  ),
);

/// «Склад»: приёмка перемещений, перемещение, списание, ревизия.
class StockOpsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final incoming = ref.watch(incomingTransfersProvider).value ?? const [];
    final manager = ref.watch(isManagerProvider).value ?? false;
    void open(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));

    return _page(
      l10n.opsTitle,
      ListView(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        children: [
          if (incoming.isNotEmpty) ...[
            Text(l10n.opsIncoming, style: OrdoTypography.subtitle),
            const SizedBox(height: OrdoSpacing.xs),
            for (final t in incoming)
              Padding(
                padding: const EdgeInsets.only(bottom: OrdoSpacing.xs),
                child: OrdoCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.opsIncomingFrom(t.fromName, t.toName),
                              style: OrdoTypography.label,
                            ),
                            Text(
                              l10n.opsItems(t.count),
                              style: OrdoTypography.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      OrdoButton(
                        label: l10n.opsReceive,
                        expand: false,
                        onPressed: () async {
                          await ref
                              .read(stockOpsRepositoryProvider)
                              .receiveTransfer(t);
                          if (context.mounted) {
                            _toast(context, l10n.opsReceived);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: OrdoSpacing.lg),
          ],
          OrdoCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.local_shipping_outlined),
                  title: Text(l10n.opsTransfer, style: OrdoTypography.label),
                  subtitle: Text(l10n.opsTransferHint),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => open(const MoveScreen(writeOff: false)),
                ),
                if (manager) ...[
                  ListTile(
                    leading: const Icon(Icons.delete_outline),
                    title: Text(l10n.opsWriteOff, style: OrdoTypography.label),
                    subtitle: Text(l10n.opsWriteOffHint),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => open(const MoveScreen(writeOff: true)),
                  ),
                  ListTile(
                    leading: const Icon(Icons.fact_check_outlined),
                    title: Text(l10n.opsCount, style: OrdoTypography.label),
                    subtitle: Text(l10n.opsCountHint),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => open(const CountScreen()),
                  ),
                ],
              ],
            ),
          ),
          if (!manager) ...[
            const SizedBox(height: OrdoSpacing.sm),
            Text(l10n.opsOnlyManagers, style: OrdoTypography.bodySmall),
          ],
        ],
      ),
    );
  }
}

/// Перемещение ([writeOff] = false) или списание: набор строк сканом или
/// из каталога, затем один документ.
class MoveScreen extends ConsumerStatefulWidget {
  const new({required this.writeOff, super.key});

  final bool writeOff;

  @override
  ConsumerState<MoveScreen> createState() => _MoveScreenState();
}

class _MoveScreenState extends ConsumerState<MoveScreen> {
  final _items = <MoveItem>[];
  WorkLocation? _to;
  WriteOffReason _reason = WriteOffReason.damaged;
  final _note = TextEditingController();
  bool _posting = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// `false` — строка уже есть (тот же телефон).
  bool _add(MoveItem item) {
    final index = _items.indexWhere((i) => i.key == item.key);
    if (index >= 0) {
      if (item.isUnit) return false;
      setState(
        () =>
            _items[index] = _items[index].withQty(_items[index].qty + item.qty),
      );
      return true;
    }
    setState(() => _items.add(item));
    return true;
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
        if (mounted) _toast(context, l10n.opsUnknownCode);
      case Err(:final failure):
        await scanFeedback(ok: false);
        if (mounted) _toast(context, _failureText(l10n, failure));
      case Ok(:final value) when value.variant.isSerial && !value.isUnit:
        await scanFeedback(ok: false);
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
    if (units.isEmpty) {
      _toast(context, l10n.opsNoUnits);
      return;
    }
    final unit = await showModalBottomSheet<MoveItem>(
      context: context,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          for (final u in units)
            if (!_items.any((i) => i.key == u.key))
              ListTile(
                title: Text(u.imei ?? '', style: OrdoTypography.label),
                onTap: () => Navigator.of(context).pop(u),
              ),
        ],
      ),
    );
    if (unit != null) _add(unit);
  }

  Future<void> _post() async {
    final l10n = AppLocalizations.of(context);
    final location = ref.read(currentLocationProvider);
    if (location == null) return;
    final repo = ref.read(stockOpsRepositoryProvider);
    setState(() => _posting = true);
    final result = widget.writeOff
        ? await repo.writeOff(location, _reason, _items, note: _note.text)
        : await repo.sendTransfer(location, _to!, _items);
    if (!mounted) return;
    setState(() => _posting = false);
    switch (result) {
      case Ok():
        _toast(context, widget.writeOff ? l10n.opsWrittenOff : l10n.opsSent);
        Navigator.of(context).pop();
      case Err(:final failure):
        _toast(context, _failureText(l10n, failure));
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
    final ready =
        !_posting && _items.isNotEmpty && (widget.writeOff || _to != null);

    return _page(
      widget.writeOff ? l10n.opsWriteOff : l10n.opsTransfer,
      ListView(
        padding: const EdgeInsets.all(OrdoSpacing.screen),
        children: [
          if (location != null)
            Text(location.name, style: OrdoTypography.bodySmall),
          const SizedBox(height: OrdoSpacing.sm),
          Text(
            widget.writeOff ? l10n.opsReason : l10n.opsTo,
            style: OrdoTypography.subtitle,
          ),
          const SizedBox(height: OrdoSpacing.xs),
          Wrap(
            spacing: OrdoSpacing.xs,
            runSpacing: OrdoSpacing.xs,
            children: widget.writeOff
                ? [
                    for (final r in WriteOffReason.values)
                      OrdoChip(
                        label: _reasonLabel(l10n, r),
                        selected: r == _reason,
                        onSelected: (_) => setState(() => _reason = r),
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
          if (widget.writeOff) ...[
            const SizedBox(height: OrdoSpacing.sm),
            OrdoTextField(controller: _note, label: l10n.opsNote),
          ],
          const SizedBox(height: OrdoSpacing.lg),
          Row(
            children: [
              Expanded(
                child: OrdoButton.secondary(
                  label: l10n.opsScan,
                  icon: Icons.qr_code_scanner,
                  onPressed: () => _scanSheet(context, _onCode),
                ),
              ),
              const SizedBox(width: OrdoSpacing.sm),
              Expanded(
                child: OrdoButton.secondary(
                  label: l10n.opsPick,
                  icon: Icons.search,
                  onPressed: _pick,
                ),
              ),
            ],
          ),
          const SizedBox(height: OrdoSpacing.md),
          if (_items.isEmpty)
            Text(l10n.opsEmpty, style: OrdoTypography.bodySmall)
          else
            for (final (index, item) in _items.indexed)
              _ItemRow(
                title: item.variant.title,
                subtitle: item.imei,
                qty: item.isUnit ? null : item.qty,
                onQty: (v) => setState(
                  () => v < 1
                      ? _items.removeAt(index)
                      : _items[index] = item.withQty(v),
                ),
                onRemove: () => setState(() => _items.removeAt(index)),
              ),
        ],
      ),
      bottom: OrdoButton(
        label: widget.writeOff ? l10n.opsPostWriteOff : l10n.opsSend,
        onPressed: ready ? _post : null,
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const new({
    required this.title,
    required this.onQty,
    this.subtitle,
    this.qty,
    this.onRemove,
    this.trailing,
  });

  final String title;
  final String? subtitle;

  /// `null` — телефон, количество не меняется.
  final int? qty;
  final ValueChanged<int> onQty;
  final VoidCallback? onRemove;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: OrdoSpacing.xs),
    child: OrdoCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: OrdoTypography.label),
                if (subtitle case final s?)
                  Text(s, style: OrdoTypography.bodySmall),
              ],
            ),
          ),
          ?trailing,
          if (qty case final n?) ...[
            IconButton(
              onPressed: () => onQty(n - 1),
              icon: const Icon(Icons.remove),
            ),
            Text('$n', style: OrdoTypography.label),
            IconButton(
              onPressed: () => onQty(n + 1),
              icon: const Icon(Icons.add),
            ),
          ] else if (onRemove case final remove?)
            IconButton(onPressed: remove, icon: const Icon(Icons.close)),
        ],
      ),
    ),
  );
}

/// Ревизия: список того, что должно быть на полке, отмечается сканом или
/// кнопками. В конце — недостача и излишек в штуках и сомах.
class CountScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<CountScreen> createState() => _CountScreenState();
}

class _CountScreenState extends ConsumerState<CountScreen> {
  List<CountItem>? _items;
  bool _posting = false;

  @override
  void initState() {
    super.initState();
    unawaited(Future.microtask(_load));
  }

  Future<void> _load() async {
    final location = ref.read(currentLocationProvider);
    if (location == null) return;
    final items = await ref
        .read(stockOpsRepositoryProvider)
        .countSheet(location.id);
    if (mounted) setState(() => _items = items);
  }

  void _set(int index, int value) =>
      setState(() => _items![index] = _items![index].withCounted(value));

  Future<void> _onCode(String code) async {
    final l10n = AppLocalizations.of(context);
    final location = ref.read(currentLocationProvider);
    final items = _items;
    if (location == null || items == null) return;
    final result = await ref
        .read(stockOpsRepositoryProvider)
        .itemByCode(location.id, code);
    if (!mounted) return;
    final key = switch (result) {
      Ok(:final value) => value.key,
      _ => null,
    };
    final index = key == null ? -1 : items.indexWhere((i) => i.key == key);
    if (index < 0) {
      await scanFeedback(ok: false);
      if (mounted) _toast(context, l10n.opsUnknownCode);
      return;
    }
    final item = items[index];
    if (item.unitId != null && item.counted >= 1) {
      await scanFeedback(ok: false);
      return;
    }
    _set(index, item.counted + 1);
    await scanFeedback(ok: true);
  }

  Future<void> _finish() async {
    final l10n = AppLocalizations.of(context);
    final location = ref.read(currentLocationProvider);
    final items = _items;
    if (location == null || items == null) return;
    final result = CountResult.fromItems(items, Currency.kgs);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.opsCountFinish),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (result.matches) Text(l10n.opsCountMatches),
            if (result.shortageQty > 0)
              Text(
                l10n.opsCountShortage(
                  result.shortage.format(),
                  result.shortageQty,
                ),
                style: OrdoTypography.label.copyWith(color: OrdoColors.danger),
              ),
            if (result.surplusQty > 0)
              Text(
                l10n.opsCountSurplus(
                  result.surplus.format(),
                  result.surplusQty,
                ),
                style: OrdoTypography.label,
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonClose),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.opsCountConfirm),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _posting = true);
    final posted = await ref
        .read(stockOpsRepositoryProvider)
        .postCount(location, items);
    if (!mounted) return;
    setState(() => _posting = false);
    switch (posted) {
      case Ok():
        _toast(context, l10n.opsCountDone);
        Navigator.of(context).pop();
      case Err(:final failure):
        _toast(context, _failureText(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = _items;
    final counted = items?.fold(0, (s, i) => s + i.counted) ?? 0;
    final expected = items?.fold(0, (s, i) => s + i.expected) ?? 0;
    return _page(
      l10n.opsCount,
      items == null
          ? const Center(child: CircularProgressIndicator())
          : OrdoLazyList(
              padding: const EdgeInsets.all(OrdoSpacing.screen),
              header: [
                Text(l10n.opsCountHelp, style: OrdoTypography.bodySmall),
                const SizedBox(height: OrdoSpacing.sm),
                Text(
                  l10n.opsCountProgress(counted, expected),
                  style: OrdoTypography.subtitle,
                ),
                const SizedBox(height: OrdoSpacing.sm),
                OrdoButton.secondary(
                  label: l10n.opsScan,
                  icon: Icons.qr_code_scanner,
                  onPressed: () => _scanSheet(context, _onCode),
                ),
                const SizedBox(height: OrdoSpacing.md),
                if (items.isEmpty)
                  Text(l10n.opsCountEmpty, style: OrdoTypography.bodySmall),
              ],
              itemCount: items.length,
              itemBuilder: (_, index) {
                final item = items[index];
                return _ItemRow(
                  title: item.variant.title,
                  subtitle: item.imei ?? '${item.counted} / ${item.expected}',
                  qty: item.unitId == null ? item.counted : null,
                  onQty: (v) => _set(index, v),
                  trailing: item.unitId == null
                      ? null
                      : Checkbox(
                          value: item.counted > 0,
                          onChanged: (v) => _set(index, v ?? false ? 1 : 0),
                        ),
                );
              },
            ),
      bottom: OrdoButton(
        label: l10n.opsCountFinish,
        onPressed: items == null || items.isEmpty || _posting ? null : _finish,
      ),
    );
  }
}
