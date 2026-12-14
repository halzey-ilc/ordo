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
      MarketTooManyAsks() => l10n.torgTooManyAsks,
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
    final offline = error is MarketNetworkError;
    return Center(
      child: SingleChildScrollView(
        child: OrdoEmptyState(
          icon: offline ? OrdoIcons.cloudOff : OrdoIcons.errorOutline,
          tone: offline ? OrdoStateTone.offline : OrdoStateTone.error,
          title: marketFailureText(l10n, error),
          actions: [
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
      serial ? OrdoIcons.smartphone : OrdoIcons.headphonesOutlined,
      size: size / 2,
      color: OrdoColors.graphite,
    ),
  );
}

/// Аватар магазина: две буквы названия.
class ShopAvatar extends StatelessWidget {
  const new({
    required this.name,
    this.highlight = false,
    this.dark = false,
    super.key,
  });

  final String name;

  /// На тёмном табло Торга графитовая плашка не видна.
  final bool dark;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: highlight
            ? OrdoColors.accent
            : dark
            ? OrdoColors.primaryLight
            : OrdoColors.torgBackground,
        shape: BoxShape.circle,
      ),
      child: Text(
        OrdoAvatar.initials(name),
        style: OrdoTypography.label.copyWith(
          color: highlight
              ? OrdoColors.graphite
              : dark
              ? OrdoColors.onGraphite
              : OrdoColors.torgSignal,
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
