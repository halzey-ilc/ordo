import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Пузырь сообщения: свои справа бирюзовые, чужие слева белые.
class ChatBubble extends StatelessWidget {
  const new({required this.message, required this.showName, super.key});

  final ChatMessage message;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mine = message.mine;
    final foreground = mine ? OrdoColors.onGraphite : OrdoColors.graphite;
    const radius = Radius.circular(OrdoRadii.lg);
    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          // Ширина списка, а не экрана: на планшете список может быть уже.
          constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.8),
          child: Container(
            margin: const EdgeInsets.only(top: OrdoSpacing.sm),
            padding: const EdgeInsets.fromLTRB(
              OrdoSpacing.md,
              OrdoSpacing.sm,
              OrdoSpacing.md,
              OrdoSpacing.xs + 2,
            ),
            decoration: BoxDecoration(
              color: mine ? OrdoColors.primary : OrdoColors.surface,
              // Хвостик со стороны автора, как в привычных мессенджерах.
              borderRadius: BorderRadius.only(
                topLeft: radius,
                topRight: radius,
                bottomLeft: mine
                    ? radius
                    : const Radius.circular(OrdoRadii.sm / 2),
                bottomRight: mine
                    ? const Radius.circular(OrdoRadii.sm / 2)
                    : radius,
              ),
            ),
            // По ширине текста, а не всей строки: время прижато вправо
            // внутри пузыря и не растягивает его.
            child: IntrinsicWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showName)
                    Text(
                      message.fromBuyer
                          ? l10n.chatBuyer
                          : message.senderName ?? l10n.chatNoName,
                      style: OrdoTypography.footnote.copyWith(
                        color: OrdoColors.primary,
                        fontWeight: OrdoTypography.semibold,
                      ),
                    ),
                  Text(
                    message.body,
                    style: OrdoTypography.body.copyWith(color: foreground),
                  ),
                  Text(
                    DateFormat.Hm('ru').format(message.createdAt),
                    textAlign: TextAlign.right,
                    style: OrdoTypography.caption.copyWith(
                      color: mine
                          ? OrdoColors.onPrimaryMuted
                          : OrdoColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Поле «Сообщение» и круглая кнопка отправки. [onAttach] — кнопка «+»
/// слева: карточка товара в группе этажа.
class ChatComposer extends StatelessWidget {
  const new({
    required this.controller,
    required this.onSend,
    this.onAttach,
    this.attachLabel,
    super.key,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback? onAttach;
  final String? attachLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      color: OrdoColors.surface,
      padding: const EdgeInsets.fromLTRB(
        OrdoSpacing.screen,
        OrdoSpacing.sm,
        OrdoSpacing.sm,
        OrdoSpacing.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (onAttach != null) ...[
            IconButton.filledTonal(
              tooltip: attachLabel,
              onPressed: onAttach,
              style: IconButton.styleFrom(
                backgroundColor: OrdoColors.primaryContainer,
                foregroundColor: OrdoColors.primary,
                minimumSize: const Size.square(OrdoSizes.controlSmall),
              ),
              icon: const Icon(Icons.add),
            ),
            const SizedBox(width: OrdoSpacing.sm),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 5,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              style: OrdoTypography.body,
              decoration: InputDecoration(
                hintText: l10n.chatMessageHint,
                counterText: '',
                filled: true,
                fillColor: OrdoColors.background,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: OrdoSpacing.lg,
                  vertical: OrdoSpacing.md,
                ),
                border: _noBorder,
                enabledBorder: _noBorder,
                focusedBorder: _noBorder,
              ),
            ),
          ),
          const SizedBox(width: OrdoSpacing.sm),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => IconButton.filled(
              tooltip: l10n.chatSend,
              onPressed: controller.text.trim().isEmpty ? null : onSend,
              style: IconButton.styleFrom(
                backgroundColor: OrdoColors.accent,
                foregroundColor: OrdoColors.graphite,
                minimumSize: const Size.square(OrdoSizes.controlSmall),
              ),
              icon: const Icon(Icons.arrow_upward),
            ),
          ),
        ],
      ),
    );
  }
}

const _noBorder = OutlineInputBorder(
  borderRadius: OrdoRadii.pillAll,
  borderSide: BorderSide.none,
);
