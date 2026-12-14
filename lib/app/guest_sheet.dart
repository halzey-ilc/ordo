import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Профиль, пока человек не вошёл: зарегистрировать магазин или войти.
Future<void> showGuestSheet(
  BuildContext context, {
  required VoidCallback onOpenShop,
  required VoidCallback onSignIn,
}) => showOrdoSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: OrdoColors.background,
  shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
  builder: (context) {
    VoidCallback leave(VoidCallback go) => () {
      Navigator.of(context).pop();
      go();
    };
    return _GuestSheet(
      onOpenShop: leave(onOpenShop),
      onSignIn: leave(onSignIn),
    );
  },
);

class _GuestSheet extends StatelessWidget {
  const new({required this.onOpenShop, required this.onSignIn});

  final VoidCallback onOpenShop;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          OrdoSpacing.screen,
          0,
          OrdoSpacing.screen,
          OrdoSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(OrdoSpacing.xl),
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(
                gradient: OrdoGradients.shopWorld,
                borderRadius: OrdoRadii.lgAll,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const OrdoWordmark.onDark(height: 30),
                  const SizedBox(height: OrdoSpacing.lg),
                  Text(
                    l10n.guestShopTitle,
                    style: OrdoTypography.title1.copyWith(
                      color: OrdoColors.onGraphite,
                    ),
                  ),
                  const SizedBox(height: OrdoSpacing.md),
                  for (final (icon, text) in [
                    (OrdoIcons.inventory2Outlined, l10n.guestShopStock),
                    (OrdoIcons.storefrontOutlined, l10n.guestShopMarket),
                    (OrdoIcons.groupOutlined, l10n.guestShopTeam),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
                      child: Row(
                        spacing: OrdoSpacing.md,
                        children: [
                          Icon(icon, size: 20, color: OrdoColors.accent),
                          Expanded(
                            child: Text(
                              text,
                              style: OrdoTypography.subhead.copyWith(
                                color: OrdoColors.onPrimaryMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: OrdoSpacing.md),
                  OrdoButton(label: l10n.guestShopOpen, onPressed: onOpenShop),
                ],
              ),
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoButton.secondary(label: l10n.guestSignIn, onPressed: onSignIn),
            const SizedBox(height: OrdoSpacing.sm),
            Text(
              l10n.guestSignInHint,
              textAlign: TextAlign.center,
              style: OrdoTypography.footnote.copyWith(color: OrdoColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
