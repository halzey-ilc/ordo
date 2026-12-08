import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/market/domain/market.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Текст ошибки маркета для человека.
String marketFailureText(AppLocalizations l10n, Object error) =>
    switch (error) {
      MarketNetworkError() => l10n.marketErrorNetwork,
      MarketNotAvailable() => l10n.marketErrorNotAvailable,
      MarketRequestClosed() => l10n.marketErrorClosed,
      MarketBelowMinPrice() => l10n.marketErrorBelowMin,
      MarketInvalidImei() => l10n.marketErrorImei,
      MarketNotAllowed() => l10n.marketErrorNotAllowed,
      _ => l10n.marketErrorUnexpected,
    };

void showMarketError(BuildContext context, Object error) {
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(marketFailureText(l10n, error))));
}

/// Ошибка загрузки с кнопкой «Повторить».
class MarketErrorView extends StatelessWidget {
  const new({required this.error, required this.onRetry, super.key});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(OrdoSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 40, color: OrdoColors.muted),
            const SizedBox(height: OrdoSpacing.sm),
            Text(
              marketFailureText(l10n, error),
              textAlign: TextAlign.center,
              style: OrdoTypography.body.copyWith(color: OrdoColors.muted),
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoButton.secondary(
              label: l10n.marketRetry,
              expand: false,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

/// Квадратная иконка товара: телефон или аксессуар.
class ItemIcon extends StatelessWidget {
  const new({required this.serial, this.size = 48, super.key});

  final bool serial;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      color: OrdoColors.surfaceSunken,
      borderRadius: OrdoRadii.mdAll,
    ),
    child: Icon(
      serial ? Icons.smartphone : Icons.headphones_outlined,
      size: size / 2,
      color: OrdoColors.graphite,
    ),
  );
}

/// Аватар магазина: две буквы названия.
class ShopAvatar extends StatelessWidget {
  const new({required this.name, this.highlight = false, super.key});

  final String name;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final letters = name
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0])
        .join();
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: highlight ? OrdoColors.accent : OrdoColors.graphite,
        borderRadius: OrdoRadii.mdAll,
      ),
      child: Text(
        letters.toUpperCase(),
        style: OrdoTypography.label.copyWith(
          color: highlight ? OrdoColors.graphite : OrdoColors.onGraphite,
        ),
      ),
    );
  }
}

/// Небольшая плашка: «осталось 2», «в наличии».
class Tag extends StatelessWidget {
  const new(this.text, {this.color = OrdoColors.success, super.key});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: OrdoSpacing.sm,
      vertical: OrdoSpacing.xxs,
    ),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: OrdoRadii.pillAll,
    ),
    child: Text(text, style: OrdoTypography.caption.copyWith(color: color)),
  );
}

String stockTag(AppLocalizations l10n, int qty) =>
    qty <= 2 ? l10n.marketLeft(qty) : l10n.marketInStock;
