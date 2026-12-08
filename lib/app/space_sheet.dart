import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Шторка «Куда перейти»: свои точки магазина, Ordo Market и Ordo Торг.
/// Тот же номер, без повторного входа.
Future<void> showSpaceSheet(
  BuildContext context,
  WidgetRef ref, {
  required ValueChanged<bool> onSpace,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => Consumer(
    builder: (context, ref, _) {
      final l10n = AppLocalizations.of(context);
      final locations = ref.watch(workLocationsProvider).value ?? const [];
      final current = ref.watch(currentLocationProvider);
      final manager = ref.watch(isManagerProvider).value ?? false;
      return SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: OrdoSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xlg),
              child: Text(l10n.spaceTitle, style: OrdoTypography.title1),
            ),
            OrdoSectionHeader(l10n.spaceMyShops),
            OrdoGroup(
              children: [
                for (final location in locations)
                  OrdoRow(
                    leading: const OrdoSpaceLogo(OrdoSpace.shop),
                    title: location.name,
                    subtitle: manager ? l10n.spaceOwner : l10n.spaceStaff,
                    trailing: location.id == current?.id
                        ? const Icon(
                            Icons.check_circle,
                            color: OrdoColors.primary,
                          )
                        : null,
                    chevron: false,
                    onTap: () {
                      ref
                          .read(currentLocationProvider.notifier)
                          .select(location);
                      Navigator.of(context).pop();
                    },
                  ),
              ],
            ),
            OrdoSectionHeader(l10n.spaceForMe),
            OrdoGroup(
              children: [
                OrdoRow(
                  leading: const OrdoSpaceLogo(OrdoSpace.market),
                  title: l10n.spaceMarket,
                  subtitle: l10n.spaceMarketHint,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSpace(false);
                  },
                ),
                OrdoRow(
                  leading: const OrdoSpaceLogo(OrdoSpace.torg),
                  title: l10n.spaceTorg,
                  subtitle: l10n.spaceTorgHint,
                  onTap: () {
                    Navigator.of(context).pop();
                    onSpace(true);
                  },
                ),
              ],
            ),
          ],
        ),
      );
    },
  ),
);
