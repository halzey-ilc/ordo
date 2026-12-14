import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_presence.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/phone_lookup.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Имя экранов «нового чата»: после создания они закрываются разом, и
/// «назад» ведёт в список, а не обратно в выбор людей.
const newChatRoute = 'new-chat';

/// Следующий шаг «нового чата».
Future<void> pushNewChatStep(BuildContext context, Widget screen) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: newChatRoute),
        builder: (_) => screen,
      ),
    );

/// Закрывает все шаги и открывает [chat].
void finishNewChat(BuildContext context, Widget chat) =>
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => chat),
      (route) => route.settings.name != newChatRoute,
    );

/// Роль коллеги словом.
String contactRole(AppLocalizations l10n, String role) => switch (role) {
  'owner' => l10n.chatRoleOwner,
  'admin' => l10n.chatRoleAdmin,
  'person' => l10n.chatRolePerson,
  _ => l10n.chatRoleSeller,
};

/// Коллеги группой: аватар, имя, «в сети» и роль. С [picked] справа круглая
/// отметка.
class ContactList extends ConsumerWidget {
  const new({
    required this.query,
    required this.onTap,
    this.picked,
    this.exclude = const {},
    super.key,
  });

  final String query;
  final ValueChanged<ChatContact> onTap;

  /// Отмеченные id; `null` — выбирают одного, отметок нет.
  final Set<String>? picked;

  /// Уже в группе: не показываем.
  final Set<String> exclude;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final contacts = ref.watch(chatContactsProvider);
    if (contacts.error case final error? when !contacts.hasValue) {
      return OrdoEmptyState(
        icon: OrdoIcons.cloudOffOutlined,
        tone: OrdoStateTone.offline,
        title: chatErrorText(l10n, error),
        actions: [
          OrdoButton.secondary(
            label: l10n.marketRetry,
            onPressed: () => ref.invalidate(chatContactsProvider),
          ),
        ],
      );
    }
    final all = contacts.value;
    if (all == null) {
      return const Padding(
        padding: EdgeInsets.all(OrdoSpacing.xl),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (all.isEmpty) {
      return OrdoEmptyState(
        icon: OrdoIcons.groupAddOutlined,
        title: l10n.chatNoContacts,
        message: l10n.chatNoContactsHint,
      );
    }
    final words = query.trim().toLowerCase();
    final shown = [
      for (final c in all)
        if (!exclude.contains(c.userId) &&
            '${c.name} ${c.orgName} @${c.nickname ?? ''}'
                .toLowerCase()
                .contains(words))
          c,
    ];
    if (shown.isEmpty) {
      // Номер и ник ищет [PhoneLookup], второй ответ «не нашли» только путает.
      if (phoneInQuery(query) != null || nicknameInQuery(query) != null) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.all(OrdoSpacing.xl),
        child: Text(
          words.isEmpty ? l10n.pickPeopleAllIn : l10n.pickPeopleNotFound,
          textAlign: TextAlign.center,
          style: OrdoTypography.subhead.copyWith(color: OrdoColors.muted),
        ),
      );
    }
    final seen =
        ref
            .watch(chatPresenceProvider(all.map((c) => c.userId).join(',')))
            .value ??
        const <String, DateTime>{};
    final now = DateTime.now();
    return OrdoGroup(
      children: [
        for (final c in shown)
          ContactRow(
            contact: c,
            status: presenceText(l10n, seen[c.userId], now),
            online: isOnline(seen[c.userId], now),
            picked: picked?.contains(c.userId),
            onTap: () => onTap(c),
          ),
      ],
    );
  }
}

/// Строка коллеги. Зелёная точка на аватаре — в сети.
class ContactRow extends StatelessWidget {
  const new({
    required this.contact,
    required this.status,
    required this.online,
    required this.onTap,
    this.picked,
    super.key,
  });

  final ChatContact contact;
  final String? status;
  final bool online;
  final bool? picked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = contact.name ?? l10n.chatNoName;
    return Semantics(
      selected: picked,
      child: OrdoRow(
        leading: Stack(
          children: [
            PersonAvatar(name, path: contact.avatarPath, size: 44),
            if (online)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: OrdoColors.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: OrdoColors.surface, width: 2),
                  ),
                ),
              ),
          ],
        ),
        title: name,
        subtitle: [
          if (contact.nickname case final nick?) '@$nick',
          ?status,
          '${contactRole(l10n, contact.role)} ${contact.orgName}'.trim(),
        ].join(' · '),
        trailing: picked == null ? null : RoundCheck(on: picked!),
        chevron: false,
        onTap: onTap,
      ),
    );
  }
}

/// Круглая отметка: появляется с лёгкой пружинкой.
class RoundCheck extends StatelessWidget {
  const new({required this.on, super.key});

  final bool on;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: OrdoMotion.of(context, OrdoMotion.fast),
    curve: OrdoMotion.curve,
    width: 26,
    height: 26,
    decoration: BoxDecoration(
      color: on ? OrdoColors.primary : OrdoColors.transparent,
      shape: BoxShape.circle,
      border: Border.all(
        color: on ? OrdoColors.primary : OrdoColors.chevron,
        width: 2,
      ),
    ),
    child: AnimatedScale(
      scale: on ? 1 : 0,
      duration: OrdoMotion.of(context, OrdoMotion.fast),
      curve: Curves.easeOutBack,
      child: const Icon(
        OrdoIcons.check,
        size: 16,
        color: OrdoColors.onGraphite,
      ),
    ),
  );
}
