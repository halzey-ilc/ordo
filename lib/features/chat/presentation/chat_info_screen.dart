import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_presence.dart';
import 'package:ordo/features/chat/presentation/chat_screen.dart';
import 'package:ordo/features/chat/presentation/chat_view_model.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/group_form_screen.dart';
import 'package:ordo/features/chat/presentation/pick_people_screen.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «О чате»: большое фото, участники, состав группы. Сюда ведёт касание
/// шапки переписки.
class ChatInfoScreen extends ConsumerWidget {
  const new({required this.chatId, this.phone, super.key});

  final String chatId;

  /// Номер, который шапка уже знает: покупателя — из заказа.
  final String? phone;

  void _toast(BuildContext context, String text) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));

  Future<bool> _ask(
    BuildContext context,
    String title,
    String text,
    String action,
  ) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(AppLocalizations.of(context).commonCancel),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: OrdoColors.danger),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _remove(
    BuildContext context,
    WidgetRef ref,
    ChatPerson person,
  ) async {
    final l10n = AppLocalizations.of(context);
    final name = person.name ?? l10n.chatNoName;
    final ok = await _ask(
      context,
      l10n.infoRemoveAsk(name),
      l10n.infoRemoveText,
      l10n.infoRemove,
    );
    if (!ok) return;
    final result = await ref
        .read(chatRepositoryProvider)
        .removePerson(chatId, userId: person.userId);
    if (!context.mounted) return;
    if (result case Err(:final failure)) {
      _toast(context, chatErrorText(l10n, failure));
    }
  }

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final ok = await _ask(
      context,
      l10n.infoLeaveAsk,
      l10n.infoLeaveText,
      l10n.infoLeave,
    );
    if (!ok) return;
    final result = await ref.read(chatRepositoryProvider).removePerson(chatId);
    if (!context.mounted) return;
    switch (result) {
      case Ok():
        // Закрываем и «О чате», и саму переписку.
        Navigator.of(context)
          ..pop()
          ..pop();
      case Err(:final failure):
        _toast(context, chatErrorText(l10n, failure));
    }
  }

  Future<void> _add(
    BuildContext context,
    WidgetRef ref,
    Set<String> inside,
  ) async {
    final l10n = AppLocalizations.of(context);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PickPeopleScreen.many(
          exclude: inside,
          action: l10n.pickPeopleAdd,
          onDone: (context, people) async {
            final result = await ref.read(chatRepositoryProvider).addPeople(
              chatId,
              [for (final p in people) p.userId],
            );
            if (!context.mounted) return;
            switch (result) {
              case Ok():
                Navigator.of(context).pop();
              case Err(:final failure):
                _toast(context, chatErrorText(l10n, failure));
            }
          },
        ),
      ),
    );
  }

  Future<void> _write(
    BuildContext context,
    WidgetRef ref,
    ChatPerson person,
  ) async {
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(chatRepositoryProvider)
        .create(memberIds: [person.userId]);
    if (!context.mounted) return;
    switch (result) {
      case Ok(:final value):
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ChatScreen(
              chatId: value,
              fallbackTitle: person.name ?? l10n.chatNoName,
            ),
          ),
        );
      case Err(:final failure):
        _toast(context, chatErrorText(l10n, failure));
    }
  }

  Future<void> _person(
    BuildContext context,
    WidgetRef ref,
    ChatPerson person, {
    required bool canRemove,
    required bool canWrite,
  }) async {
    final l10n = AppLocalizations.of(context);
    final action = await showOrdoMenu<String>(
      context,
      title: person.name ?? l10n.chatNoName,
      items: [
        if (canWrite)
          OrdoMenuItem(
            value: 'write',
            icon: OrdoIcons.chatBubbleOutline,
            title: l10n.infoWrite,
          ),
        if (canRemove)
          OrdoMenuItem(
            value: 'remove',
            icon: OrdoIcons.removeCircleOutline,
            danger: true,
            title: l10n.infoRemove,
          ),
      ],
    );
    if (action == null || !context.mounted) return;
    await (action == 'write'
        ? _write(context, ref, person)
        : _remove(context, ref, person));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final chat = ref.watch(chatProvider(chatId)).value;
    // Чат исчез: вышли из группы с другого телефона.
    if (chat == null) return Scaffold(appBar: AppBar());
    final people = ref.watch(chatPeopleProvider(chatId)).value ?? const [];
    final group = chat.kind == ChatKind.group;
    final many = group || chat.kind == ChatKind.floor;
    final title = chatTitle(l10n, chat);
    final other = chat.otherUserId;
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
                    : other ?? '',
              ),
            )
            .value ??
        const <String, DateTime>{};
    final photo = chat.photoPath;
    return Scaffold(
      appBar: AppBar(
        title: Text(many ? l10n.infoGroup : l10n.infoChat),
        actions: [
          if (group)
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
      body: ListView(
        padding: const EdgeInsets.only(bottom: OrdoSpacing.xl),
        children: [
          const SizedBox(height: OrdoSpacing.sm),
          Center(
            child: GestureDetector(
              onTap: photo == null
                  ? null
                  : () => unawaited(PersonAvatarView.open(context, photo)),
              child: ChatAvatar(chat: chat, title: title, size: 112),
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
          const SizedBox(height: OrdoSpacing.xs),
          Text(
            many
                ? l10n.groupPeople(people.length)
                : presenceText(l10n, seen[other], now) ??
                      chatSubtitle(l10n, chat),
            textAlign: TextAlign.center,
            style: OrdoTypography.subhead.copyWith(
              color: !many && isOnline(seen[other], now)
                  ? OrdoColors.success
                  : OrdoColors.muted,
            ),
          ),
          if (phone case final phone? when phone.isNotEmpty) ...[
            const SizedBox(height: OrdoSpacing.lg),
            OrdoQuickActions(
              children: [
                OrdoQuickAction(
                  icon: OrdoIcons.whatsapp,
                  label: l10n.debtWrite,
                  onPressed: () => unawaited(openWhatsApp(phone, '')),
                ),
                OrdoQuickAction(
                  icon: OrdoIcons.callOutlined,
                  label: l10n.debtCall,
                  onPressed: () => unawaited(callPhone(phone)),
                ),
              ],
            ),
          ],
          if (chat.inviteCode case final code?) ...[
            const SizedBox(height: OrdoSpacing.lg),
            OrdoGroup(
              children: [
                OrdoRow(
                  leading: const OrdoIconTile(OrdoIcons.copyOutlined),
                  title: l10n.infoCode,
                  subtitle: l10n.infoCodeHint(code),
                  chevron: false,
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: code));
                    if (context.mounted) {
                      _toast(context, l10n.chatFloorCodeCopied);
                    }
                  },
                ),
              ],
            ),
          ],
          if (many) ...[
            OrdoSectionHeader(l10n.infoMembers),
            OrdoGroup(
              children: [
                if (group)
                  OrdoRow(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: OrdoColors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        OrdoIcons.personAddAltOutlined,
                        size: 20,
                        color: OrdoColors.primary,
                      ),
                    ),
                    title: l10n.infoAddPerson,
                    chevron: false,
                    onTap: () =>
                        _add(context, ref, {for (final p in people) p.userId}),
                  ),
                for (final p in people)
                  OrdoRow(
                    leading: PersonAvatar(
                      p.name ?? l10n.chatNoName,
                      path: p.avatarPath,
                    ),
                    title: p.name ?? l10n.chatNoName,
                    subtitle: [
                      if (p.me)
                        l10n.infoYou
                      else
                        ?presenceText(l10n, seen[p.userId], now),
                      if (p.creator) l10n.infoCreator,
                    ].join(' · ').nullIfEmpty,
                    chevron: false,
                    // В группе этажа люди из чужих магазинов: личный чат
                    // с ними сервер не откроет.
                    onTap: p.me || !group
                        ? null
                        : () => _person(
                            context,
                            ref,
                            p,
                            canWrite: true,
                            canRemove: chat.mineGroup,
                          ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: OrdoSpacing.xlg),
          OrdoGroup(
            children: [
              OrdoRow(
                leading: const OrdoIconTile(
                  OrdoIcons.archiveOutlined,
                  color: OrdoColors.offline,
                ),
                title: l10n.infoHide,
                subtitle: l10n.chatEditHint,
                chevron: false,
                onTap: () async {
                  await ref.read(chatRepositoryProvider).hide(chatId);
                  if (!context.mounted) return;
                  Navigator.of(context)
                    ..pop()
                    ..pop();
                },
              ),
              if (group)
                OrdoRow(
                  leading: const OrdoIconTile(
                    OrdoIcons.logout,
                    color: OrdoColors.danger,
                  ),
                  title: l10n.infoLeave,
                  chevron: false,
                  onTap: () => _leave(context, ref),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
