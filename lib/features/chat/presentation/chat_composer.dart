import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/chat/presentation/chat_meta.dart';
import 'package:ordo/features/chat/presentation/chat_skin.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Поле «Сообщение» одной мягкой капсулой: слева «прикрепить» или таймер
/// инкогнито, справа отправка. Над полем — на что отвечают или что правят.
class ChatComposer extends StatelessWidget {
  const new({
    required this.controller,
    required this.onSend,
    this.focusNode,
    this.onAttach,
    this.onRecord,
    this.onCircle,
    this.skin = const ChatSkin(),
    this.leading,
    this.above,
    this.replyTo,
    this.editing,
    this.onCancelReply,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final VoidCallback onSend;
  final VoidCallback? onAttach;

  /// Голосовое: кнопка стоит на месте отправки, пока поле пустое.
  final VoidCallback? onRecord;

  /// Снять кружок: кнопка внутри пустого поля.
  final VoidCallback? onCircle;
  final ChatSkin skin;

  /// Вместо «прикрепить»: срок исчезновения в инкогнито-чате.
  final Widget? leading;

  /// Подсказки над полем: люди для «@», быстрые ответы.
  final Widget? above;
  final ChatMessage? replyTo;

  /// Сообщение, которое исправляют.
  final ChatMessage? editing;

  /// Передумать отвечать или править.
  final VoidCallback? onCancelReply;

  static const double _height = OrdoSizes.minTouchTarget;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = skin.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.bar,
        border: Border(top: BorderSide(color: palette.line)),
      ),
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.sm,
        OrdoSpacing.sm,
        OrdoSpacing.sm,
        OrdoSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?above,
          OrdoAnimatedSize(
            duration: OrdoMotion.fast,
            alignment: Alignment.bottomCenter,
            child: (editing ?? replyTo) == null
                ? const SizedBox(width: double.infinity)
                : _Banner(
                    message: (editing ?? replyTo)!,
                    editing: editing != null,
                    palette: palette,
                    onCancel: onCancelReply,
                  ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              ?leading,
              if (onAttach != null)
                _Round(
                  label: l10n.chatAttach,
                  icon: OrdoIcons.add,
                  color: palette.action,
                  onTap: onAttach,
                ),
              const SizedBox(width: OrdoSpacing.xxs),
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(minHeight: _height),
                  decoration: BoxDecoration(
                    color: palette.field,
                    borderRadius: OrdoRadii.xlAll,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: _field(l10n)),
                      if (onCircle != null)
                        ListenableBuilder(
                          listenable: controller,
                          builder: (context, child) => AnimatedSwitcher(
                            duration: OrdoMotion.of(context, OrdoMotion.fast),
                            child: controller.text.isEmpty
                                ? child
                                : const SizedBox.shrink(),
                          ),
                          child: _Round(
                            label: l10n.chatCircleRecord,
                            icon: OrdoIcons.videocamOutlined,
                            color: palette.dim,
                            onTap: onCircle,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: OrdoSpacing.xs),
              ListenableBuilder(
                listenable: controller,
                builder: (context, _) => _send(context, l10n),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(AppLocalizations l10n) {
    final palette = skin.palette;
    return TextField(
      controller: controller,
      focusNode: focusNode,
      minLines: 1,
      maxLines: 6,
      maxLength: 2000,
      cursorColor: palette.action,
      keyboardAppearance: palette.dark ? Brightness.dark : Brightness.light,
      textCapitalization: TextCapitalization.sentences,
      style: OrdoTypography.chatText.copyWith(
        fontSize: skin.textSize,
        color: palette.text,
      ),
      decoration: InputDecoration(
        hintText: l10n.chatMessageHint,
        hintStyle: OrdoTypography.chatText.copyWith(
          fontSize: skin.textSize,
          color: palette.dim,
        ),
        counterText: '',
        filled: false,
        isDense: true,
        contentPadding: const EdgeInsets.fromLTRB(
          OrdoSpacing.lg,
          OrdoSpacing.md + 1,
          OrdoSpacing.sm,
          OrdoSpacing.md + 1,
        ),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
      ),
    );
  }

  /// Микрофон превращается в «отправить», а не подменяется рывком.
  Widget _send(BuildContext context, AppLocalizations l10n) {
    final palette = skin.palette;
    final empty = controller.text.trim().isEmpty;
    final mic = onRecord != null && empty && editing == null;
    return AnimatedSwitcher(
      duration: OrdoMotion.of(context, OrdoMotion.fast),
      switchInCurve: OrdoMotion.curve,
      transitionBuilder: (child, animation) => ScaleTransition(
        scale: animation,
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: mic
          ? _Round(
              key: const ValueKey('mic'),
              label: l10n.chatVoiceRecord,
              icon: OrdoIcons.micNone,
              color: palette.action,
              onTap: onRecord,
            )
          : _Round(
              key: const ValueKey('send'),
              label: editing == null ? l10n.chatSend : l10n.commonSave,
              icon: editing == null ? OrdoIcons.arrowUpward : OrdoIcons.check,
              color: empty ? palette.dim : OrdoColors.graphite,
              fill: empty ? palette.field : OrdoColors.accent,
              onTap: empty ? null : onSend,
            ),
    );
  }
}

/// На что отвечают или что правят.
class _Banner extends StatelessWidget {
  const new({
    required this.message,
    required this.editing,
    required this.palette,
    required this.onCancel,
  });

  final ChatMessage message;
  final bool editing;
  final ChatPalette palette;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: OrdoSpacing.sm),
      child: Row(
        children: [
          SizedBox(
            width: OrdoSizes.controlSmall,
            child: Icon(
              editing ? OrdoIcons.editOutlined : OrdoIcons.reply,
              size: 20,
              color: palette.action,
            ),
          ),
          Expanded(
            child: ChatQuoteView(
              author: editing ? l10n.chatEditing : chatAuthor(l10n, message),
              text: message.body,
              palette: palette,
            ),
          ),
          IconButton(
            tooltip: editing ? l10n.chatCancel : l10n.chatReplyCancel,
            onPressed: onCancel,
            icon: Icon(OrdoIcons.close, size: 20, color: palette.dim),
          ),
        ],
      ),
    );
  }
}

class _Round extends StatelessWidget {
  const new({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.fill = OrdoColors.transparent,
    super.key,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color fill;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onTap,
    style: IconButton.styleFrom(
      backgroundColor: fill,
      disabledBackgroundColor: fill,
      minimumSize: const Size.square(ChatComposer._height),
      fixedSize: const Size.square(ChatComposer._height),
      padding: EdgeInsets.zero,
    ),
    icon: Icon(icon, size: OrdoSizes.icon, color: color),
  );
}
