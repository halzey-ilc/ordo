import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/domain/torg_haggle.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/features/market/presentation/market_widgets.dart';
import 'package:ordo/features/market/presentation/torg_desk.dart';
import 'package:ordo/features/market/presentation/torg_notice_parts.dart';
import 'package:ordo/features/market/presentation/torg_strip.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Держит карточку Торга и поздравление поверх любого экрана магазина.
///
/// Слой лежит над навигатором: с кассы и из карточки товара его тоже видно.
class TorgNoticeHost extends ConsumerStatefulWidget {
  const new({required this.onOpen, required this.child, super.key});

  /// Открыть стол торга по этому запросу.
  final ValueChanged<String> onOpen;
  final Widget child;

  @override
  ConsumerState<TorgNoticeHost> createState() => _TorgNoticeHostState();
}

class _TorgNoticeHostState extends ConsumerState<TorgNoticeHost> {
  late final TorgFold _fold;

  late final _entry = OverlayEntry(
    builder: (_) => _NoticeLayer(onOpen: (id) => widget.onOpen(id)),
  );

  @override
  void initState() {
    super.initState();
    _fold = ref.read(torgFoldProvider.notifier);
    // Менять провайдер посреди сборки экрана нельзя.
    scheduleMicrotask(() => _fold.host(on: true));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Overlay.of(context, rootOverlay: true).insert(_entry);
    });
  }

  @override
  void dispose() {
    scheduleMicrotask(() => _fold.host(on: false));
    if (_entry.mounted) _entry.remove();
    _entry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _NoticeLayer extends ConsumerWidget {
  const new({required this.onOpen});

  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final desk = ref.watch(torgDeskProvider);
    final vm = ref.read(torgDeskProvider.notifier);
    if (desk.deal case final deal?) {
      return OrdoCelebration(
        key: ValueKey('deal:${deal.id}'),
        title: l10n.dealShopTitle,
        amount: deal.myPrice?.format() ?? '',
        item: deal.myProduct ?? deal.title,
        note: deal.kind == TorgKind.buy ? l10n.dealShopNote : null,
        action: l10n.dealNext,
        onDone: () {
          if (desk.orgId case final org?) {
            ref.invalidate(shopOrdersProvider(org));
          }
          vm.celebrated();
        },
      );
    }
    final notice = desk.notice;
    if (notice == null) return const SizedBox.shrink();
    final key = TorgDeskState.keyOf(notice);
    final fold = ref.read(torgFoldProvider.notifier);
    // В переписке вместо карточки — полоска под шапкой (TorgStrip).
    if (ref.watch(
      torgFoldProvider.select((f) => f.screens > 0 && f.opened != key),
    )) {
      return const SizedBox.shrink();
    }
    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(OrdoSpacing.md),
          child: TorgNoticeCard(
            key: ValueKey(key),
            announce: () => fold.announce(key),
            request: notice,
            manager: ref.watch(isManagerProvider).value ?? false,
            onLater: vm.later,
            onOpen: () {
              vm.seen();
              onOpen(notice.id);
            },
            onAnswer: (price) => vm.answer(notice, price),
          ),
        ),
      ),
    );
  }
}

/// «Покупатель просит 92 000»: цена и кнопка прямо в уведомлении.
class TorgNoticeCard extends StatefulWidget {
  const new({
    required this.request,
    required this.manager,
    required this.onLater,
    required this.onOpen,
    required this.onAnswer,
    this.announce,
    super.key,
  });

  final ShopRequest request;
  final bool manager;

  /// Звенеть ли: о просьбе могли уже сказать полоской. `null` — да.
  final bool Function()? announce;
  final VoidCallback onLater;
  final VoidCallback onOpen;
  final Future<Result<void, MarketFailure>> Function(Money price) onAnswer;

  @override
  State<TorgNoticeCard> createState() => _TorgNoticeCardState();
}

class _TorgNoticeCardState extends State<TorgNoticeCard> {
  Timer? _second;
  var _busy = false;
  MarketFailure? _failure;

  @override
  void initState() {
    super.initState();
    if (!(widget.announce?.call() ?? true)) return;
    // Два толчка подряд: так не спутать с откликом кнопки.
    unawaited(SystemSound.play(SystemSoundType.alert));
    unawaited(HapticFeedback.heavyImpact());
    _second = Timer(
      OrdoMotion.fast,
      () => unawaited(HapticFeedback.heavyImpact()),
    );
  }

  @override
  void dispose() {
    _second?.cancel();
    super.dispose();
  }

  Future<void> _answer(Money price) async {
    setState(() => _busy = true);
    final result = await widget.onAnswer(price);
    if (!mounted) return;
    // Получилось — карточка уйдёт сама вместе с просьбой.
    setState(() {
      _busy = false;
      _failure = switch (result) {
        Ok() => null,
        Err(:final failure) => failure,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final r = widget.request;
    final haggle = TorgHaggle(r, manager: widget.manager);
    final head = torgNoticeHead(l10n, r);
    final price = torgNoticePrice(r);
    // Что отправит главная кнопка; null — сначала за стол торга.
    final reply = switch (r) {
      _ when r.countered => r.buyerPrice,
      _ when r.awaitingApproval => r.myPrice,
      _ when r.kind == TorgKind.buy => r.salePrice,
      _ => null,
    };
    final give = reply != null && haggle.allowed(reply) ? reply : null;
    final name = r.myProduct ?? r.title;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Dismissible(
        key: const ValueKey('notice'),
        direction: DismissDirection.up,
        onDismissed: (_) => widget.onLater(),
        child: NoticeGlass(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NoticeTile(name: name, phone: r.kind == TorgKind.buy),
                  const SizedBox(width: OrdoSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          head,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OrdoTypography.caption.copyWith(
                            color: OrdoColors.torgChampagne,
                          ),
                        ),
                        if (price != null) _Price(request: r, price: price),
                        Text(
                          _failure == null
                              ? name
                              : marketFailureText(l10n, _failure!),
                          maxLines: _failure == null ? 1 : 3,
                          overflow: TextOverflow.ellipsis,
                          style: OrdoTypography.footnote.copyWith(
                            color: _failure == null
                                ? OrdoColors.torgDim
                                : OrdoColors.torgDanger,
                          ),
                        ),
                      ],
                    ),
                  ),
                  NoticeClose(onPressed: widget.onLater),
                ],
              ),
              const SizedBox(height: OrdoSpacing.md),
              Row(
                spacing: OrdoSpacing.sm,
                children: [
                  if (give != null)
                    Expanded(
                      flex: 3,
                      child: NoticeButton(
                        // Та же сумма уже крупно выше: повторять незачем.
                        label: give == price
                            ? l10n.haggleGiveShort
                            : l10n.haggleOffer(give.format()),
                        semanticLabel: l10n.haggleGive(give.format()),
                        gold: true,
                        busy: _busy,
                        onPressed: () => _answer(give),
                      ),
                    ),
                  Expanded(
                    flex: 2,
                    child: NoticeButton(
                      label: l10n.haggleOpen,
                      gold: give == null,
                      onPressed: widget.onOpen,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// «98 000 сом» и насколько это ниже нашей цены.
class _Price extends StatelessWidget {
  const new({required this.request, required this.price});

  final ShopRequest request;
  final Money price;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final r = request;
    // Бюджет — ещё не просьба: так и подписываем.
    final text = r.countered || r.myPrice != null
        ? price.format()
        : l10n.torgUpTo(price.format());
    final gap = switch (r.myPrice) {
      final mine? when r.countered && mine > price => mine - price,
      _ => null,
    };
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Text(
            text,
            style: OrdoTypography.title2.copyWith(color: OrdoColors.torgText),
          ),
          if (gap != null) ...[
            const SizedBox(width: OrdoSpacing.sm),
            Text(
              '−${gap.format()}',
              style: OrdoTypography.footnote.copyWith(
                color: OrdoColors.torgDim,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
