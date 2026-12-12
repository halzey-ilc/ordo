import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/features/market/presentation/market_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Что нового на витринах: где упала цена и что привезли. Строка медленно
/// едет по кругу; с «уменьшить движение» стоит, и её листают пальцем. Нет
/// событий или связи — строки нет.
class MarketTicker extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<MarketTicker> createState() => _MarketTickerState();
}

class _MarketTickerState extends ConsumerState<MarketTicker>
    with SingleTickerProviderStateMixin {
  /// Пикселей в секунду: успеть прочитать на ходу.
  static const _speed = 32;

  final _scroll = ScrollController();
  late final Ticker _ticker = createTicker(_move);
  Duration _last = Duration.zero;

  void _move(Duration elapsed) {
    final passed = elapsed - _last;
    _last = elapsed;
    if (!_scroll.hasClients) return;
    _scroll.jumpTo(_scroll.offset + _speed * passed.inMicroseconds / 1000000);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = OrdoMotion.isReduced(context);
    if (still && _ticker.isActive) _ticker.stop();
    if (!still && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(marketFeedProvider).value ?? const [];
    if (events.isEmpty) return const SizedBox.shrink();
    return Container(
      height: OrdoSizes.compactControl,
      margin: const EdgeInsets.only(top: OrdoSpacing.md),
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.pillAll,
      ),
      child: ListView.builder(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: OrdoSpacing.lg),
        itemBuilder: (context, i) => Padding(
          padding: const EdgeInsets.only(right: OrdoSpacing.xl),
          child: _Event(event: events[i % events.length]),
        ),
      ),
    );
  }
}

class _Event extends StatelessWidget {
  const new({required this.event});

  final MarketEvent event;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final old = event.oldPrice;
    return Align(
      alignment: Alignment.centerLeft,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: event.isDrop && old != null
                  ? '↓ ${(old - event.price).format()} '
                  : '${l10n.marketEventQty(event.qty)} ',
              style: TextStyle(
                color: event.isDrop ? OrdoColors.success : OrdoColors.graphite,
                fontWeight: OrdoTypography.bold,
              ),
            ),
            TextSpan(text: '${event.title} · ${event.shopName}'),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
      ),
    );
  }
}
