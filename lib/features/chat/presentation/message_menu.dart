import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_reactions.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Что сделать с сообщением.
enum MessageAction { reply, copy, edit, pin, unpin, delete }

/// Меню сообщения снизу, под большим пальцем: отметки и действия.
/// [onReact] вызывается сразу, действие возвращается.
Future<MessageAction?> showMessageMenu(
  BuildContext context, {
  required ChatMessage message,
  required ChatSummary chat,
  required ValueChanged<ChatReaction?> onReact,
}) {
  final l10n = AppLocalizations.of(context);
  final now = DateTime.now();
  final pinned = chat.pinnedMessageId == message.id;
  final items = [
    if (chat.canWrite)
      OrdoMenuItem(
        value: MessageAction.reply,
        icon: OrdoIcons.reply,
        title: l10n.chatReply,
      ),
    // Инкогнито не копируется: текст пережил бы само сообщение.
    if (!chat.isIncognito)
      OrdoMenuItem(
        value: MessageAction.copy,
        icon: OrdoIcons.copyOutlined,
        title: l10n.chatCopy,
      ),
    if (message.canEdit(now))
      OrdoMenuItem(
        value: MessageAction.edit,
        icon: OrdoIcons.editOutlined,
        title: l10n.chatEditMessage,
      ),
    if (chat.canPin && !chat.isIncognito && !message.pending)
      OrdoMenuItem(
        value: pinned ? MessageAction.unpin : MessageAction.pin,
        icon: OrdoIcons.pushPinOutlined,
        title: pinned ? l10n.chatUnpinMessage : l10n.chatPinMessage,
      ),
    if (message.canDelete(now) ||
        (chat.isGroup && chat.iAmAdmin && !message.pending))
      OrdoMenuItem(
        value: MessageAction.delete,
        icon: OrdoIcons.deleteOutline,
        title: l10n.chatDeleteMessage,
        danger: true,
      ),
  ];
  return showOrdoSheet<MessageAction>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: OrdoSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ReactionPicker(
              selected: message.myReaction,
              onPick: (reaction) {
                Navigator.of(context).pop();
                onReact(reaction);
              },
            ),
            const SizedBox(height: OrdoSpacing.md),
            OrdoGroup(
              children: [
                for (final item in items)
                  OrdoRow(
                    leading: Icon(
                      item.icon,
                      color: item.danger
                          ? OrdoColors.danger
                          : OrdoColors.primary,
                    ),
                    title: item.title,
                    chevron: false,
                    onTap: () => Navigator.of(context).pop(item.value),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
