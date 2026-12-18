part of 'market_product_parts.dart';

// Выбор памяти и цвета, карточка лучшей цены.

/// Память кнопками справа от названия. Варианты без памяти в названии
/// (наушники, чехлы) показываем обычными чипами под ним.
class StoragePicker extends StatelessWidget {
  const new({
    required this.variants,
    required this.current,
    required this.onSelected,
    super.key,
  });

  final List<MarketProduct> variants;
  final MarketProduct current;
  final ValueChanged<MarketProduct> onSelected;

  static List<String> storages(List<MarketProduct> variants) =>
      {for (final v in variants) ?storageOf(v.best.variantName)}.toList();

  @override
  Widget build(BuildContext context) {
    final selected = storageOf(current.best.variantName);
    return Container(
      padding: const EdgeInsets.all(OrdoSpacing.xxs),
      decoration: const BoxDecoration(
        color: OrdoColors.surfaceSunken,
        borderRadius: OrdoRadii.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final s in storages(variants))
            Semantics(
              button: true,
              selected: s == selected,
              child: GestureDetector(
                onTap: () {
                  final next = withStorage(variants, current, s);
                  if (next != null) onSelected(next);
                },
                child: AnimatedContainer(
                  duration: OrdoMotion.of(context, OrdoMotion.fast),
                  constraints: const BoxConstraints(
                    minHeight: OrdoSizes.compactControl,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrdoSpacing.md,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: s == selected
                        ? OrdoColors.surface
                        : OrdoColors.transparent,
                    boxShadow: s == selected ? OrdoShadows.thumb : null,
                    borderRadius: OrdoRadii.pillAll,
                  ),
                  child: Text(
                    // «ГБ» понятны и так, «ТБ» оставляем: «1» ни о чём.
                    s.replaceFirst(RegExp(r'\s*ГБ$'), ''),
                    semanticsLabel: s,
                    style: OrdoTypography.label,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Кружки цветов поверх фото: только те, что есть в наличии с этой памятью.
class FinishPicker extends StatelessWidget {
  const new({
    required this.variants,
    required this.current,
    required this.onSelected,
    super.key,
  });

  final List<MarketProduct> variants;
  final MarketProduct current;
  final ValueChanged<MarketProduct> onSelected;

  @override
  Widget build(BuildContext context) {
    final storage = storageOf(current.best.variantName);
    final finishes = <PhoneFinish, MarketProduct>{};
    for (final v in variants) {
      final finish = PhoneFinish.fromName(v.best.variantName);
      if (finish != null && storageOf(v.best.variantName) == storage) {
        finishes.putIfAbsent(finish, () => v);
      }
    }
    if (finishes.length < 2) return const SizedBox.shrink();
    return Column(
      children: [
        for (final MapEntry(:key, :value) in finishes.entries)
          Semantics(
            button: true,
            selected: value.best.groupKey == current.best.groupKey,
            label: value.best.variantName,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onSelected(value),
              child: SizedBox.square(
                dimension: OrdoSizes.controlSmall,
                child: Center(
                  child: Container(
                    width: 30,
                    height: 30,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 2,
                        color: value.best.groupKey == current.best.groupKey
                            ? OrdoColors.primary
                            : OrdoColors.transparent,
                      ),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: key.colors[1],
                        shape: BoxShape.circle,
                        border: Border.all(color: OrdoColors.border),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// «Лучшая цена» и как она менялась. График появляется, когда цена хоть
/// раз изменилась: прямая линия ничего не говорит.
class BestPriceCard extends ConsumerWidget {
  const new({required this.product, super.key});

  final MarketProduct product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final price = product.best.price;
    final ids = {for (final o in product.offers) o.variantId}.toList()..sort();
    final history = bestPriceHistory(
      ref.watch(priceHistoryProvider(ids.join(','))).value ?? const [],
      currency: price.currency,
    );
    final monthAgo = DateTime.now().subtract(const Duration(days: 30));
    final before =
        history.where((p) => p.at.isBefore(monthAgo)).lastOrNull ??
        history.firstOrNull;
    final drop = before == null ? null : before.price - price;
    final saving = product.maxPrice - price;
    return OrdoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.marketBestPrice.toUpperCase(),
            style: OrdoTypography.caption.copyWith(color: OrdoColors.muted),
          ),
          Wrap(
            spacing: OrdoSpacing.md,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OrdoPrice(
                price,
                style: OrdoTypography.amountMedium,
                unitSize: 17,
              ),
              if (drop != null && drop.isPositive)
                OrdoBadge(
                  l10n.marketPriceDrop(drop.format()),
                  tone: OrdoBadgeTone.success,
                ),
            ],
          ),
          if (saving.isPositive)
            Text(
              l10n.marketCheaperThan(saving.format()),
              style: OrdoTypography.footnote.copyWith(
                color: OrdoColors.success,
              ),
            ),
          if (history.length > 1) ...[
            const SizedBox(height: OrdoSpacing.sm),
            SizedBox(
              height: 54,
              width: double.infinity,
              child: CustomPaint(
                painter: _PricePainter([
                  for (final p in history) (p.at, p.price),
                  (DateTime.now(), price),
                ]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PricePainter extends CustomPainter {
  const new(this.points);

  final List<(DateTime, Money)> points;

  @override
  void paint(Canvas canvas, Size size) {
    final from = points.first.$1.millisecondsSinceEpoch;
    final span = max(1, points.last.$1.millisecondsSinceEpoch - from);
    final values = [for (final (_, m) in points) m.amountMinor];
    final low = values.reduce(min);
    final range = max(1, values.reduce(max) - low);
    Offset at(int i) => Offset(
      (points[i].$1.millisecondsSinceEpoch - from) / span * (size.width - 8),
      6 + (1 - (values[i] - low) / range) * (size.height - 12),
    );
    // Линия монотонная: горбов, которых у цены не было, она не рисует.
    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < points.length; i++) {
      final from = at(i - 1);
      final to = at(i);
      final middle = (from.dx + to.dx) / 2;
      line.cubicTo(middle, from.dy, middle, to.dy, to.dx, to.dy);
    }
    final end = at(points.length - 1);
    final area = Path.from(line)
      ..lineTo(end.dx, size.height)
      ..lineTo(at(0).dx, size.height)
      ..close();
    canvas
      ..drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              OrdoColors.primary.withValues(alpha: 0.18),
              OrdoColors.primary.withValues(alpha: 0),
            ],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeJoin = StrokeJoin.round
          ..color = OrdoColors.primary,
      )
      ..drawCircle(end, 4, Paint()..color = OrdoColors.primary);
  }

  @override
  bool shouldRepaint(_PricePainter old) => old.points != points;
}
