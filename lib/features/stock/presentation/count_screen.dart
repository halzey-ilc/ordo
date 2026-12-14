import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/data/stock_providers.dart';
import 'package:ordo/features/stock/domain/stock_ops.dart';
import 'package:ordo/features/stock/presentation/code_scanner.dart';
import 'package:ordo/features/stock/presentation/count_widgets.dart';
import 'package:ordo/features/stock/presentation/stock_ops_widgets.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Ревизия: что должно быть на полке, отмечается сканом или кнопками.
/// Сверху живой итог: сколько отмечено, чего не хватает, что лишнее.
class CountScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<CountScreen> createState() => _CountScreenState();
}

class _CountScreenState extends ConsumerState<CountScreen> {
  List<CountItem>? _items;
  final _counted = ValueNotifier<int>(0);
  CountFilter _filter = CountFilter.all;
  var _posting = false;

  @override
  void initState() {
    super.initState();
    // Точка может прийти позже экрана (холодный старт, синхронизация):
    // грузим лист, как только она известна, а не один раз на входе.
    ref.listenManual(currentLocationProvider, (_, location) {
      if (location != null && _items == null) unawaited(_load());
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _counted.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final location = ref.read(currentLocationProvider);
    if (location == null) return;
    final items = await ref
        .read(stockOpsRepositoryProvider)
        .countSheet(location.id);
    if (mounted) setState(() => _items = items);
  }

  void _set(String key, int value) {
    final items = _items;
    if (items == null) return;
    final index = items.indexWhere((i) => i.key == key);
    if (index < 0) return;
    setState(() => items[index] = items[index].withCounted(value));
    _counted.value = countProgress(items).counted;
  }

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
    final item = key == null
        ? null
        : items.where((i) => i.key == key).firstOrNull;
    if (item == null) {
      await scanFeedback(ok: false);
      if (mounted) opsToast(context, l10n.opsUnknownCode);
      return;
    }
    // Телефон один: второй скан того же IMEI — не вторая штука.
    if (item.unitId != null && item.counted >= 1) {
      await scanFeedback(ok: false);
      return;
    }
    _set(item.key, item.counted + 1);
    await scanFeedback(ok: true);
  }

  Future<void> _finish() async {
    final l10n = AppLocalizations.of(context);
    final location = ref.read(currentLocationProvider);
    final items = _items;
    if (location == null || items == null) return;
    final ok = await showCountConfirm(
      context,
      CountResult.fromItems(items, Currency.kgs),
    );
    if (!ok || !mounted) return;
    setState(() => _posting = true);
    final posted = await ref
        .read(stockOpsRepositoryProvider)
        .postCount(location, items);
    if (!mounted) return;
    setState(() => _posting = false);
    switch (posted) {
      case Ok():
        opsToast(context, l10n.opsCountDone);
        Navigator.of(context).pop();
      case Err(:final failure):
        opsToast(context, opsFailureText(l10n, failure));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final location = ref.watch(currentLocationProvider);
    final items = _items;
    final visible = items == null
        ? const <CountItem>[]
        : [
            for (final item in items)
              if (_filter.accepts(item.status)) item,
          ];

    return OpsPage(
      title: l10n.opsCount,
      subtitle: location?.name,
      backLabel: l10n.opsTitle,
      bottom: OrdoButton(
        label: l10n.opsCountFinish,
        loading: _posting,
        onPressed: items == null || items.isEmpty ? null : _finish,
      ),
      children: [
        if (items == null)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (items.isEmpty)
          OpsBox(
            child: Padding(
              padding: const EdgeInsets.only(top: OrdoSpacing.xl),
              child: OrdoEmptyState(
                icon: OrdoIcons.inventory2Outlined,
                title: l10n.opsCountEmpty,
              ),
            ),
          )
        else ...[
          OpsBox(
            child: Padding(
              padding: const EdgeInsets.only(top: OrdoSpacing.lg),
              child: CountSummaryCard(items: items),
            ),
          ),
          OpsBox(
            child: Padding(
              padding: const EdgeInsets.only(top: OrdoSpacing.md),
              child: OrdoButton(
                label: l10n.opsScan,
                icon: OrdoIcons.photoCameraOutlined,
                variant: OrdoButtonVariant.tonal,
                onPressed: () =>
                    showOpsScanner(context, onCode: _onCode, count: _counted),
              ),
            ),
          ),
          OpsBox(
            child: Padding(
              padding: const EdgeInsets.only(top: OrdoSpacing.md),
              child: Wrap(
                spacing: OrdoSpacing.sm,
                children: [
                  for (final filter in CountFilter.values)
                    OrdoChip(
                      label: countFilterLabel(l10n, filter),
                      selected: filter == _filter,
                      count: items
                          .where((i) => filter.accepts(i.status))
                          .length,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: OrdoSpacing.md)),
          if (visible.isEmpty)
            OpsBox(
              child: Text(
                l10n.opsCountFilterEmpty,
                textAlign: TextAlign.center,
                style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: OrdoSpacing.screen,
              ),
              sliver: SliverList.builder(
                itemCount: visible.length,
                itemBuilder: (context, index) => CountRow(
                  key: ValueKey(visible[index].key),
                  item: visible[index],
                  first: index == 0,
                  last: index == visible.length - 1,
                  onCounted: (value) => _set(visible[index].key, value),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
