import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/torg_desk.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'torg_strip.g.dart';

/// Заголовок просьбы для карточки и полоски.
String torgNoticeHead(AppLocalizations l10n, ShopRequest r) => switch (r) {
  _ when r.countered => l10n.haggleAsks,
  _ when r.awaitingApproval => l10n.torgNoticeAgent,
  _ when r.kind == TorgKind.tradeIn => l10n.torgNoticeTradeIn,
  _ => l10n.torgNoticeNew,
};

/// Сумма просьбы: сколько просят, наша цена или бюджет.
Money? torgNoticePrice(ShopRequest r) =>
    r.countered ? r.buyerPrice : r.myPrice ?? r.target;

/// Свёрнута ли карточка Торга. `screens` — сколько открыто экранов, где
/// она закрыла бы работу; `opened` — просьба, которую там развернули;
/// `hosted` — слой уведомлений есть, то есть человек в своём магазине.
typedef TorgFoldState = ({bool hosted, int screens, String? opened});

@Riverpod(keepAlive: true)
class TorgFold extends _$TorgFold {
  final _announced = <String>{};

  @override
  TorgFoldState build() => (hosted: false, screens: 0, opened: null);

  void host({required bool on}) {
    if (ref.mounted) _put(hosted: on, opened: state.opened);
  }

  void _put({bool? hosted, int by = 0, String? opened}) => state = (
    hosted: hosted ?? state.hosted,
    screens: state.screens + by,
    opened: opened,
  );

  void enter() {
    if (ref.mounted) _put(by: 1);
  }

  void leave() {
    if (ref.mounted) _put(by: -1);
  }

  void open(String key) => _put(opened: key);

  /// `true` один раз на просьбу: развернули карточку или вышли из чата —
  /// второй раз не звоним.
  bool announce(String key) => _announced.add(key);
}

/// Просьба из Торга одной строкой. Стоит под шапкой переписки вместо
/// большой карточки; касание разворачивает её.
class TorgStrip extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<TorgStrip> createState() => _TorgStripState();
}

class _TorgStripState extends ConsumerState<TorgStrip> {
  late final TorgFold _fold;

  @override
  void initState() {
    super.initState();
    // Менять провайдер посреди сборки экрана нельзя.
    _fold = ref.read(torgFoldProvider.notifier);
    scheduleMicrotask(_fold.enter);
  }

  @override
  void dispose() {
    scheduleMicrotask(_fold.leave);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Покупателю вне магазина Торг не опрашиваем: слоя уведомлений там нет.
    final notice = ref.watch(torgFoldProvider.select((f) => f.hosted))
        ? ref.watch(torgDeskProvider.select((d) => d.notice))
        : null;
    final opened = ref.watch(torgFoldProvider.select((f) => f.opened));
    final key = notice == null ? null : TorgDeskState.keyOf(notice);
    return OrdoAnimatedSize(
      alignment: Alignment.topCenter,
      child: notice == null || opened == key
          ? const SizedBox(width: double.infinity)
          : _Line(
              key: ValueKey(key),
              request: notice,
              onShown: () {
                // В разговоре не звеним: хватит лёгкого толчка.
                if (_fold.announce(key!)) {
                  unawaited(HapticFeedback.lightImpact());
                }
              },
              onOpen: () => _fold.open(key!),
              onLater: ref.read(torgDeskProvider.notifier).later,
            ),
    );
  }
}

class _Line extends StatefulWidget {
  const new({
    required this.request,
    required this.onShown,
    required this.onOpen,
    required this.onLater,
    super.key,
  });

  final ShopRequest request;
  final VoidCallback onShown;
  final VoidCallback onOpen;
  final VoidCallback onLater;

  @override
  State<_Line> createState() => _LineState();
}

class _LineState extends State<_Line> {
  @override
  void initState() {
    super.initState();
    widget.onShown();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final head = torgNoticeHead(l10n, widget.request);
    final price = torgNoticePrice(widget.request)?.format();
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: OrdoSizes.controlSmall),
        decoration: const BoxDecoration(gradient: OrdoGradients.torgNotice),
        child: Row(
          children: [
            Expanded(
              child: Pressable(
                semanticLabel: [head, ?price].join(' '),
                onPressed: widget.onOpen,
                child: Padding(
                  padding: const EdgeInsets.only(left: OrdoSpacing.lg),
                  child: Row(
                    children: [
                      const Icon(
                        OrdoIcons.showChart,
                        size: 18,
                        color: OrdoColors.torgSignal,
                      ),
                      const SizedBox(width: OrdoSpacing.sm),
                      Flexible(
                        child: Text(
                          head,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: OrdoTypography.subhead.copyWith(
                            color: OrdoColors.torgChampagne,
                          ),
                        ),
                      ),
                      if (price != null) ...[
                        const SizedBox(width: OrdoSpacing.sm),
                        Text(
                          price,
                          style: OrdoTypography.label.copyWith(
                            color: OrdoColors.torgText,
                          ),
                        ),
                      ],
                      const Icon(
                        OrdoIcons.expandMore,
                        size: 20,
                        color: OrdoColors.torgDim,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.torgNoticeLater,
              onPressed: widget.onLater,
              icon: const Icon(
                OrdoIcons.close,
                size: 18,
                color: OrdoColors.torgDim,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
