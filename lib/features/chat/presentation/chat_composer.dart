import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_bubble.dart';
import 'package:ordo/features/chat/presentation/chat_palette.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Поле «Сообщение»: слева скрепка или таймер инкогнито, справа отправка.
/// Над полем — сообщение, на которое отвечают.
class ChatComposer extends StatelessWidget {
  const new({
    required this.controller,
    required this.onSend,
    this.onAttach,
    this.onRecord,
    this.onCircle,
    this.palette = ChatPalette.light,
    this.leading,
    this.replyTo,
    this.onCancelReply,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback? onAttach;

  /// Голосовое: кнопка стоит на месте отправки, пока поле пустое.
  final VoidCallback? onRecord;

  /// Снять кружок: кнопка внутри пустого поля.
  final VoidCallback? onCircle;
  final ChatPalette palette;

  /// Вместо скрепки: срок исчезновения в инкогнито-чате.
  final Widget? leading;
  final ChatMessage? replyTo;
  final VoidCallback? onCancelReply;

  static const _button = BoxConstraints.tightFor(
    width: OrdoSizes.controlSmall,
    height: OrdoSizes.controlSmall,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reply = replyTo;
    final border = OutlineInputBorder(
      borderRadius: OrdoRadii.lgAll,
      borderSide: BorderSide(color: palette.line),
    );
    return Container(
      decoration: BoxDecoration(
        color: palette.bar,
        border: Border(top: BorderSide(color: palette.line, width: 0.5)),
      ),
      padding: const EdgeInsets.all(OrdoSpacing.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSize(
            duration: OrdoMotion.of(context, OrdoMotion.fast),
            curve: OrdoMotion.curve,
            alignment: Alignment.bottomCenter,
            child: reply == null
                ? const SizedBox(width: double.infinity)
                : Row(
                    children: [
                      const SizedBox(width: OrdoSpacing.sm),
                      Expanded(
                        child: ChatQuoteView(
                          author: chatAuthor(l10n, reply),
                          text: reply.body,
                          palette: palette,
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.chatReplyCancel,
                        onPressed: onCancelReply,
                        icon: Icon(OrdoIcons.close, color: palette.dim),
                      ),
                    ],
                  ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ?leading,
              if (onAttach != null)
                IconButton(
                  tooltip: l10n.chatAttach,
                  onPressed: onAttach,
                  icon: Icon(OrdoIcons.attachFile, color: palette.action),
                ),
              const SizedBox(width: OrdoSpacing.xs),
              Expanded(
                child: ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 5,
                    maxLength: 2000,
                    textCapitalization: TextCapitalization.sentences,
                    style: OrdoTypography.callout.copyWith(color: palette.text),
                    decoration: InputDecoration(
                      hintText: l10n.chatMessageHint,
                      hintStyle: OrdoTypography.callout.copyWith(
                        color: palette.dim,
                      ),
                      counterText: '',
                      filled: true,
                      fillColor: palette.field,
                      isDense: true,
                      constraints: const BoxConstraints(
                        minHeight: OrdoSizes.controlSmall,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: OrdoSpacing.lg,
                        vertical: OrdoSpacing.md - 1,
                      ),
                      suffixIconConstraints: const BoxConstraints(
                        minWidth: OrdoSizes.controlSmall,
                        minHeight: OrdoSizes.controlSmall,
                      ),
                      suffixIcon: onCircle != null && controller.text.isEmpty
                          ? IconButton(
                              tooltip: l10n.chatCircleRecord,
                              onPressed: onCircle,
                              icon: Icon(
                                OrdoIcons.videocamOutlined,
                                size: OrdoSizes.icon,
                                color: palette.dim,
                              ),
                            )
                          : null,
                      border: border,
                      enabledBorder: border,
                      focusedBorder: border,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: OrdoSpacing.xs),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) {
                  final mic =
                      onRecord != null && controller.text.trim().isEmpty;
                  // Микрофон превращается в «отправить», а не подменяется.
                  return AnimatedSwitcher(
                    duration: OrdoMotion.of(context, OrdoMotion.fast),
                    switchInCurve: OrdoMotion.curve,
                    transitionBuilder: (child, animation) => ScaleTransition(
                      scale: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                    child: mic
                        ? IconButton(
                            key: const ValueKey('mic'),
                            tooltip: l10n.chatVoiceRecord,
                            onPressed: onRecord,
                            constraints: _button,
                            icon: Icon(
                              OrdoIcons.micNone,
                              color: palette.action,
                            ),
                          )
                        : IconButton.filled(
                            key: const ValueKey('send'),
                            tooltip: l10n.chatSend,
                            onPressed: controller.text.trim().isEmpty
                                ? null
                                : onSend,
                            constraints: _button,
                            style: IconButton.styleFrom(
                              backgroundColor: OrdoColors.accent,
                              foregroundColor: OrdoColors.graphite,
                              disabledBackgroundColor: palette.field,
                              disabledForegroundColor: palette.dim,
                            ),
                            icon: const Icon(OrdoIcons.arrowUpward),
                          ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
