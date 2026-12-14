import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_info_actions.dart';
import 'package:ordo/features/chat/presentation/chat_look_screen.dart';
import 'package:ordo/features/chat/presentation/chat_presence.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/group_form_screen.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «О чате»: фото, ник, быстрые действия и состав группы. Сюда ведёт
/// касание шапки переписки. Закрывается с `true`, если нажали «Поиск».
class ChatInfoScreen extends ConsumerStatefulWidget {
  const new({required this.chatId, this.phone, super.key});

  final String chatId;

  /// Номер, который шапка уже знает: покупателя — из заказа.
  final String? phone;

  @override
  ConsumerState<ChatInfoScreen> createState() => _ChatInfoScreenState();
}

class _ChatInfoScreenState extends ConsumerState<ChatInfoScreen> {
  /// С такого состава людей проще искать, чем листать.
  static const _searchFrom = 12;

  String _query = '';

  List<ChatPerson> _shown(List<ChatPerson> people) {
    final query = _query.trim().toLowerCase().replaceFirst('@', '');
    if (query.isEmpty) return people;
    return [
      for (final p in people)
        if ('${p.name} ${p.nickname ?? ''}'.toLowerCase().contains(query)) p,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chat = ref.watch(chatProvider(widget.chatId)).value;
    // Чат исчез: вышли из группы с другого телефона.
    if (chat == null) return Scaffold(appBar: AppBar());
    final people = ref.watch(chatPeopleProvider(chat.id)).value ?? const [];
    final actions = ChatInfoActions(context, ref, chat);
    final many = chat.isGroup;
    final now = DateTime.now();
    final seen =
        ref
            .watch(
              chatPresenceProvider(
                chat.isIncognito
                    ? ''
                    : many
                    ? [
                        for (final p in people)
                          if (!p.me) p.userId,
                      ].join(',')
                    : chat.otherUserId ?? '',
              ),
            )
            .value ??
        const <String, DateTime>{};
    final shown = many ? _shown(people) : const <ChatPerson>[];
    return Scaffold(
      appBar: AppBar(
        title: Text(many ? l10n.infoGroup : l10n.infoChat),
        actions: [
          if (many && chat.iAmAdmin)
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => GroupFormScreen.edit(chat: chat),
                ),
              ),
              child: Text(l10n.infoEdit),
            ),
        ],
      ),
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverList.list(
            children: [
              _Hero(chat: chat, seenAt: seen[chat.otherUserId], now: now),
              const SizedBox(height: OrdoSpacing.xlg),
              _QuickRow(chat: chat, phone: widget.phone),
              if (many) ...[
                const SizedBox(height: OrdoSpacing.xlg),
                _GroupSettings(chat: chat, actions: actions),
                OrdoSectionHeader(l10n.infoMembers),
                if (people.length >= _searchFrom)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      OrdoSpacing.screen,
                      0,
                      OrdoSpacing.screen,
                      OrdoSpacing.md,
                    ),
                    child: OrdoSearchField(
                      hint: l10n.infoFindPerson,
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                if (chat.kind == ChatKind.group && _query.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: OrdoSpacing.md),
                    child: OrdoGroup(
                      children: [
                        OrdoRow(
                          leading: const OrdoIconTile(
                            OrdoIcons.personAddAltOutlined,
                          ),
                          title: l10n.infoAddPerson,
                          onTap: () => unawaited(
                            actions.add({for (final p in people) p.userId}),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
          // Двести человек: строим только тех, кто на экране.
          SliverList.builder(
            itemCount: shown.length,
            itemBuilder: (context, i) => OrdoGroupItem(
              index: i,
              count: shown.length,
              child: _PersonRow(
                person: shown[i],
                seenAt: seen[shown[i].userId],
                now: now,
                onTap: shown[i].me
                    ? null
                    : () => unawaited(actions.person(shown[i])),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.only(
              top: OrdoSpacing.xlg,
              bottom: OrdoSpacing.xl,
            ),
            sliver: SliverToBoxAdapter(
              child: OrdoGroup(
                children: [
                  OrdoRow(
                    leading: const OrdoIconTile(
                      OrdoIcons.archiveOutlined,
                      color: OrdoColors.offline,
                    ),
                    title: l10n.infoHide,
                    subtitle: l10n.chatEditHint,
                    chevron: false,
                    onTap: () => unawaited(actions.hide()),
                  ),
                  if (chat.kind == ChatKind.group)
                    OrdoRow(
                      leading: const OrdoIconTile(
                        OrdoIcons.logout,
                        color: OrdoColors.danger,
                      ),
                      title: l10n.infoLeave,
                      chevron: false,
                      onTap: () => unawaited(actions.leave()),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Фото, имя, ник и когда был в сети.
class _Hero extends StatelessWidget {
  const new({required this.chat, required this.seenAt, required this.now});

  final ChatSummary chat;
  final DateTime? seenAt;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = chatTitle(l10n, chat);
    final photo = chat.photoPath;
    final nickname = chat.otherNickname;
    return Column(
      children: [
        const SizedBox(height: OrdoSpacing.sm),
        GestureDetector(
          onTap: photo == null
              ? null
              : () => unawaited(PersonAvatarView.open(context, photo)),
          child: ChatAvatar(
            chat: chat,
            title: title,
            size: 112,
            ring: OrdoColors.background,
          ),
        ),
        const SizedBox(height: OrdoSpacing.md),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.xl),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: OrdoTypography.title1,
          ),
        ),
        if (nickname != null) NicknameLink(nickname),
        const SizedBox(height: OrdoSpacing.xxs),
        Text(
          chat.isGroup
              ? l10n.groupPeople(chat.membersCount)
              : presenceText(l10n, seenAt, now) ?? chatSubtitle(l10n, chat),
          textAlign: TextAlign.center,
          style: OrdoTypography.subhead.copyWith(
            color: !chat.isGroup && isOnline(seenAt, now)
                ? OrdoColors.success
                : OrdoColors.muted,
          ),
        ),
      ],
    );
  }
}

/// Ник: касание копирует, чтобы передать знакомому.
class NicknameLink extends StatelessWidget {
  const new(this.nickname, {super.key});

  final String nickname;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () async {
      final l10n = AppLocalizations.of(context);
      await Clipboard.setData(ClipboardData(text: '@$nickname'));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.nicknameCopied)));
    },
    child: Text('@$nickname'),
  );
}

class _QuickRow extends ConsumerWidget {
  const new({required this.chat, required this.phone});

  final ChatSummary chat;
  final String? phone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final phone = this.phone;
    return OrdoQuickActions(
      children: [
        if (phone != null && phone.isNotEmpty) ...[
          OrdoQuickAction(
            icon: OrdoIcons.callOutlined,
            label: l10n.debtCall,
            onPressed: () => unawaited(callPhone(phone)),
          ),
          OrdoQuickAction(
            icon: OrdoIcons.whatsapp,
            brand: OrdoColors.whatsapp,
            label: l10n.infoWhatsApp,
            onPressed: () => unawaited(openWhatsApp(phone, '')),
          ),
        ],
        OrdoQuickAction(
          icon: chat.muted
              ? OrdoIcons.notificationsOffOutlined
              : OrdoIcons.notificationsOutlined,
          label: chat.muted ? l10n.infoSoundOff : l10n.infoSoundOn,
          onPressed: () => unawaited(
            ref
                .read(chatRepositoryProvider)
                .setMuted(chat.id, value: !chat.muted),
          ),
        ),
        OrdoQuickAction(
          icon: OrdoIcons.search,
          label: l10n.infoSearch,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        // У инкогнито оформление одно: его сразу узнают.
        if (!chat.isIncognito)
          OrdoQuickAction(
            icon: OrdoIcons.paletteOutlined,
            label: l10n.infoLook,
            onPressed: () =>
                unawaited(ChatLookScreen.open(context, chatId: chat.id)),
          ),
      ],
    );
  }
}

/// Приглашение по коду и «пишут только администраторы».
class _GroupSettings extends ConsumerWidget {
  const new({required this.chat, required this.actions});

  final ChatSummary chat;
  final ChatInfoActions actions;

  Future<void> _code(WidgetRef ref, {bool reset = false}) async {
    final context = actions.context;
    final l10n = AppLocalizations.of(context);
    var code = reset ? null : chat.inviteCode;
    if (code == null) {
      final result = await ref
          .read(chatRepositoryProvider)
          .groupCode(chat.id, reset: reset);
      if (!actions.check(result)) return;
      if (result case Ok(:final value)) code = value;
    }
    await Clipboard.setData(ClipboardData(text: code!));
    if (context.mounted) actions.toast(l10n.chatFloorCodeCopied);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final code = chat.inviteCode;
    final admin = chat.iAmAdmin;
    final rows = [
      if (code != null || admin)
        OrdoRow(
          leading: const OrdoIconTile(OrdoIcons.copyOutlined),
          title: l10n.infoInvite,
          subtitle: code == null
              ? l10n.infoInviteHint
              : l10n.infoCodeHint(code),
          chevron: false,
          trailing: code == null || !admin
              ? null
              : TextButton(
                  onPressed: () => unawaited(_code(ref, reset: true)),
                  child: Text(l10n.infoCodeReset),
                ),
          onTap: () => unawaited(_code(ref)),
        ),
      if (admin)
        OrdoRow(
          leading: const OrdoIconTile(OrdoIcons.campaignOutlined),
          title: l10n.infoAdminsOnly,
          subtitle: l10n.infoAdminsOnlyHint,
          trailing: Switch(
            value: chat.adminsOnly,
            onChanged: (value) => unawaited(actions.adminsOnly(value: value)),
          ),
        ),
    ];
    return rows.isEmpty ? const SizedBox.shrink() : OrdoGroup(children: rows);
  }
}

class _PersonRow extends StatelessWidget {
  const new({
    required this.person,
    required this.seenAt,
    required this.now,
    required this.onTap,
  });

  final ChatPerson person;
  final DateTime? seenAt;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = person.name ?? l10n.chatNoName;
    final line = [
      if (person.nickname case final nick?) '@$nick',
      if (person.me) l10n.infoYou else ?presenceText(l10n, seenAt, now),
    ].join(' · ');
    return OrdoRow(
      leading: PersonAvatar(name, path: person.avatarPath),
      title: name,
      subtitle: line.isEmpty ? null : line,
      trailing: person.creator
          ? OrdoBadge(l10n.infoCreator, tone: OrdoBadgeTone.success)
          : person.admin
          ? OrdoBadge(l10n.infoAdmin)
          : null,
      chevron: false,
      onTap: onTap,
    );
  }
}
