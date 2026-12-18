import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/market/market.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/features/profile/profile.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:ordo/features/team/team.dart';
import 'package:ordo/features/telegram/telegram.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Шторка «Аккаунт»: кто вошёл, где работаем (магазин или Маркет), точки
/// и управление. Тот же номер, без повторного входа.
Future<void> showSpaceSheet(
  BuildContext context, {
  required ValueChanged<bool> onSpace,
  required VoidCallback onPeople,
  required VoidCallback onReports,
  required VoidCallback onShopMarket,
  required VoidCallback onSettings,

  /// Открыли из Маркета: вернуться в магазин.
  VoidCallback? onShop,

  /// Покупатель: вместо магазина — предложение открыть свой. Экранов
  /// магазина в шторке тогда нет.
  VoidCallback? onOpenShop,
}) => showOrdoSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: OrdoColors.background,
  shape: const RoundedRectangleBorder(borderRadius: OrdoRadii.sheetTop),
  builder: (context) {
    // Сначала закрываем шторку, иначе она останется под новым экраном.
    VoidCallback leave(VoidCallback go) => () {
      Navigator.of(context).pop();
      go();
    };
    return _AccountSheet(
      onMarket: leave(() => onSpace(false)),
      onTorg: leave(() => onSpace(true)),
      onPeople: leave(onPeople),
      onReports: leave(onReports),
      onShopMarket: leave(onShopMarket),
      onSettings: leave(onSettings),
      onShop: onShop == null ? null : leave(onShop),
      onOpenShop: onOpenShop == null ? null : leave(onOpenShop),
    );
  },
);

class _AccountSheet extends ConsumerWidget {
  const new({
    required this.onMarket,
    required this.onTorg,
    required this.onPeople,
    required this.onReports,
    required this.onShopMarket,
    required this.onSettings,
    this.onShop,
    this.onOpenShop,
  });

  final VoidCallback? onOpenShop;

  /// `null` — мы уже в магазине.
  final VoidCallback? onShop;
  final VoidCallback onMarket;
  final VoidCallback onTorg;
  final VoidCallback onPeople;
  final VoidCallback onReports;
  final VoidCallback onShopMarket;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locations = ref.watch(workLocationsProvider).value ?? const [];
    final current = ref.watch(currentLocationProvider);
    final manager = ref.watch(isManagerProvider).value ?? false;
    final others = [
      for (final l in locations)
        if (l.id != current?.id) l,
    ];
    final org = current?.orgId;
    final people = org == null
        ? 0
        : ref.watch(teamMembersProvider(org)).value?.length ?? 0;
    // Витрина живёт на сервере: без сети значения просто нет.
    final showcase = org == null || !manager
        ? null
        : ref.watch(marketSettingsProvider(org)).value?.showcaseEnabled;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: OrdoSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: OrdoSizes.minTouchTarget,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Semantics(
                  header: true,
                  child: Text(l10n.accountTitle, style: OrdoTypography.head),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.accountDone),
                  ),
                ),
              ],
            ),
          ),
          _Me(
            role: current == null
                ? null
                : manager
                ? l10n.spaceOwner
                : l10n.spaceStaff,
          ),
          OrdoSectionHeader(l10n.accountWhere),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.lg),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: OrdoSpacing.sm,
                children: [
                  Expanded(
                    child: _Place(
                      here: onShop == null,
                      label: onShop == null
                          ? l10n.accountShopNow
                          : l10n.accountShop,
                      title: onOpenShop != null
                          ? l10n.accountOpenShop
                          : current?.name ?? '',
                      hint: onOpenShop != null
                          ? l10n.accountOpenShopHint
                          : onShop != null
                          ? l10n.accountShopBack
                          : manager
                          ? l10n.spaceOwner
                          : l10n.spaceStaff,
                      onTap:
                          onOpenShop ??
                          onShop ??
                          () => Navigator.of(context).pop(),
                    ),
                  ),
                  Expanded(
                    child: _Place(
                      here: onShop != null,
                      label: onShop == null
                          ? l10n.accountMarket
                          : l10n.accountMarketNow,
                      title: l10n.accountMarketTitle,
                      hint: l10n.accountMarketHint,
                      onTap: onMarket,
                    ),
                  ),
                ],
              ),
            ),
          ),
          for (final location in others)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OrdoSpacing.lg,
                OrdoSpacing.sm,
                OrdoSpacing.lg,
                0,
              ),
              child: Pressable(
                onPressed: () {
                  ref.read(currentLocationProvider.notifier).select(location);
                  Navigator.of(context).pop();
                },
                child: Container(
                  height: OrdoSizes.minTouchTarget,
                  padding: const EdgeInsets.symmetric(
                    horizontal: OrdoSpacing.lg,
                  ),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: OrdoColors.surface,
                    borderRadius: OrdoRadii.mdAll,
                  ),
                  child: Text(
                    l10n.accountSwitchTo(location.name),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OrdoTypography.callout.copyWith(
                      color: OrdoColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          OrdoSectionHeader(l10n.accountManage),
          OrdoGroup(
            children: [
              if (onOpenShop == null)
                OrdoRow(
                  leading: OrdoIconTile(
                    OrdoIcons.groupOutlined,
                    color: OrdoColors.avatars[0],
                  ),
                  title: l10n.accountPeople,
                  trailing: people == 0 ? null : _value('$people'),
                  onTap: onPeople,
                ),
              if (manager) ...[
                OrdoRow(
                  leading: const OrdoIconTile(
                    OrdoIcons.barChart,
                    color: OrdoColors.success,
                  ),
                  title: l10n.reportsTitle,
                  onTap: onReports,
                ),
                OrdoRow(
                  leading: const OrdoIconTile(
                    OrdoIcons.storefrontOutlined,
                    color: OrdoColors.graphite,
                    iconColor: OrdoColors.accent,
                  ),
                  title: l10n.accountShowcase,
                  trailing: showcase == null
                      ? null
                      : _value(
                          showcase ? l10n.accountOn : l10n.accountOff,
                          on: showcase,
                        ),
                  onTap: onShopMarket,
                ),
                if (org != null) TelegramRow(orgId: org),
              ],
              OrdoRow(
                leading: const OrdoIconTile(
                  OrdoIcons.showChart,
                  color: OrdoColors.torgBackground,
                  iconColor: OrdoColors.torgSignal,
                ),
                title: l10n.spaceTorg,
                onTap: onTorg,
              ),
              OrdoRow(
                leading: const OrdoIconTile(
                  OrdoIcons.settingsOutlined,
                  color: OrdoColors.offline,
                ),
                title: l10n.accountSettings,
                onTap: onSettings,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Значение справа в строке: «3», «вкл».
Widget _value(String text, {bool on = false}) => Text(
  text,
  style: OrdoTypography.callout.copyWith(
    color: on ? OrdoColors.success : OrdoColors.muted,
  ),
);

/// Аватар вошедшего: вход в «Аккаунт» с главных экранов.
class AccountAvatar extends ConsumerWidget {
  const new({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(myProfileProvider).value;
    final guest = ref.watch(currentUserIdProvider) == null;
    return Pressable(
      semanticLabel: guest ? l10n.guestAccount : l10n.accountTitle,
      onPressed: onPressed,
      child: SizedBox.square(
        dimension: OrdoSizes.minTouchTarget,
        child: Center(
          child: ExcludeSemantics(
            child: guest
                ? const _GuestAvatar()
                : PersonAvatar(
                    me?.name ?? 'O',
                    path: me?.avatarPath,
                    size: 36,
                    self: true,
                  ),
          ),
        ),
      ),
    );
  }
}

/// Вошедший человек: касание открывает «Мой профиль».
class _Me extends ConsumerWidget {
  const new({required this.role});

  /// Кто он в магазине; `null` — просто покупатель.
  final String? role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(myProfileProvider).value;
    if (me == null) return const SizedBox.shrink();
    final phone = switch (me.phone) {
      final raw? => PhoneNumber.display(raw),
      null => null,
    };
    final name = me.name ?? phone ?? l10n.teamNoName;
    return Pressable(
      semanticLabel: '$name. ${l10n.profileTitle}',
      onPressed: () => ProfileScreen.open(context),
      child: Container(
        margin: const EdgeInsets.fromLTRB(
          OrdoSpacing.lg,
          OrdoSpacing.sm,
          OrdoSpacing.lg,
          0,
        ),
        padding: const EdgeInsets.all(OrdoSpacing.lg),
        decoration: const BoxDecoration(
          color: OrdoColors.surface,
          borderRadius: OrdoRadii.mdAll,
        ),
        child: ExcludeSemantics(
          child: Row(
            children: [
              PersonAvatar(name, path: me.avatarPath, size: 60),
              const SizedBox(width: OrdoSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: OrdoTypography.title2),
                    Text(
                      [?role, if (me.name != null) ?phone].join(' · '),
                      style: OrdoTypography.footnote.copyWith(
                        color: OrdoColors.muted,
                      ),
                    ),
                    Text(
                      l10n.profileOpen,
                      style: OrdoTypography.footnote.copyWith(
                        color: OrdoColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(OrdoIcons.chevronRight, color: OrdoColors.chevron),
            ],
          ),
        ),
      ),
    );
  }
}

/// Место работы: магазин, где мы сейчас, обведён бирюзой, Маркет чёрный.
class _Place extends StatelessWidget {
  const new({
    required this.here,
    required this.label,
    required this.title,
    required this.hint,
    required this.onTap,
  });

  final bool here;
  final String label;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onTap,
    child: Container(
      padding: const EdgeInsets.all(OrdoSpacing.md),
      decoration: BoxDecoration(
        color: here ? OrdoColors.surface : OrdoColors.graphite,
        border: Border.all(
          color: here ? OrdoColors.primary : OrdoColors.graphite,
          width: 2,
        ),
        borderRadius: OrdoRadii.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: OrdoTypography.caption.copyWith(
              fontSize: 12,
              color: here ? OrdoColors.primary : OrdoColors.accent,
              fontWeight: OrdoTypography.bold,
            ),
          ),
          const SizedBox(height: OrdoSpacing.xxs),
          Text(
            title,
            style: OrdoTypography.label.copyWith(
              color: here ? OrdoColors.graphite : OrdoColors.onGraphite,
            ),
          ),
          Text(
            hint,
            style: OrdoTypography.footnote.copyWith(
              color: here ? OrdoColors.muted : OrdoColors.mutedOnDark,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Гость: силуэт вместо буквы несуществующего имени.
class _GuestAvatar extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration: const BoxDecoration(
      color: OrdoColors.primaryContainer,
      shape: BoxShape.circle,
    ),
    child: const Icon(OrdoIcons.person, size: 20, color: OrdoColors.primary),
  );
}
