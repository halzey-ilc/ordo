import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_screen.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/features/chat/presentation/pick_people_screen.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

enum _PersonAction { write, admin, remove }

/// Что делают с участниками и группой на экране «О чате».
class ChatInfoActions {
  const new(this.context, this.ref, this.chat);

  final BuildContext context;
  final WidgetRef ref;
  final ChatSummary chat;

  ChatRepository get _chats => ref.read(chatRepositoryProvider);
  AppLocalizations get _l10n => AppLocalizations.of(context);

  void toast(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  /// Говорит об ошибке; `true` — получилось.
  bool check(Result<Object?, ChatFailure> result) {
    if (!context.mounted) return false;
    if (result case Err(:final failure)) {
      toast(chatErrorText(_l10n, failure));
      return false;
    }
    return true;
  }

  Future<bool> ask(String title, String text, String action) async =>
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

  Future<void> leave() async {
    final l10n = _l10n;
    if (!await ask(l10n.infoLeaveAsk, l10n.infoLeaveText, l10n.infoLeave)) {
      return;
    }
    if (!check(await _chats.removePerson(chat.id)) || !context.mounted) return;
    // Закрываем и «О чате», и саму переписку.
    Navigator.of(context)
      ..pop()
      ..pop();
  }

  Future<void> hide() async {
    await _chats.hide(chat.id);
    if (!context.mounted) return;
    Navigator.of(context)
      ..pop()
      ..pop();
  }

  Future<void> add(Set<String> inside) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PickPeopleScreen.many(
        exclude: inside,
        action: _l10n.pickPeopleAdd,
        onDone: (context, people) async {
          final result = await _chats.addPeople(chat.id, [
            for (final p in people) p.userId,
          ]);
          if (!context.mounted) return;
          switch (result) {
            case Ok():
              Navigator.of(context).pop();
            case Err(:final failure):
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      chatErrorText(AppLocalizations.of(context), failure),
                    ),
                  ),
                );
          }
        },
      ),
    ),
  );

  Future<void> adminsOnly({required bool value}) async =>
      check(await _chats.updateGroup(chat.id, adminsOnly: value));

  Future<void> person(ChatPerson person) async {
    final l10n = _l10n;
    final name = person.name ?? l10n.chatNoName;
    final manage = chat.iAmAdmin && !person.creator;
    final action = await showOrdoMenu<_PersonAction>(
      context,
      title: name,
      items: [
        OrdoMenuItem(
          value: _PersonAction.write,
          icon: OrdoIcons.chatBubbleOutline,
          title: l10n.infoWrite,
        ),
        // Администраторов назначает тот, кто создал группу.
        if (manage && chat.mineGroup)
          OrdoMenuItem(
            value: _PersonAction.admin,
            icon: OrdoIcons.star,
            title: person.admin ? l10n.infoAdminRemove : l10n.infoAdminMake,
            subtitle: person.admin ? null : l10n.infoAdminHint,
          ),
        if (manage)
          OrdoMenuItem(
            value: _PersonAction.remove,
            icon: OrdoIcons.removeCircleOutline,
            danger: true,
            title: l10n.infoRemove,
          ),
      ],
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _PersonAction.write:
        final result = await _chats.create(memberIds: [person.userId]);
        if (!check(result) || !context.mounted) return;
        if (result case Ok(:final value)) {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ChatScreen(chatId: value, fallbackTitle: name),
            ),
          );
        }
      case _PersonAction.admin:
        check(
          await _chats.setAdmin(chat.id, person.userId, value: !person.admin),
        );
      case _PersonAction.remove:
        if (!await ask(
          l10n.infoRemoveAsk(name),
          l10n.infoRemoveText,
          l10n.infoRemove,
        )) {
          return;
        }
        check(await _chats.removePerson(chat.id, userId: person.userId));
    }
  }
}
