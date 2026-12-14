import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/assistant/presentation/assistant_skin.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Поле поручения внизу, под большим пальцем.
class AssistantComposer extends StatelessWidget {
  const new({
    required this.controller,
    required this.focus,
    required this.onSend,
    required this.onPhoto,
    required this.onMic,
    this.light = false,
    this.listening = false,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focus;
  final ValueChanged<String> onSend;
  final VoidCallback onPhoto;

  /// Сказать голосом; во время диктовки — закончить.
  final VoidCallback onMic;

  /// Светлый вид под разбором недели.
  final bool light;
  final bool listening;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 58,
      margin: const EdgeInsets.all(OrdoSpacing.lg),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: light ? OrdoColors.surface : AssistantSkin.of(context).surface,
        borderRadius: OrdoRadii.pillAll,
        border: light ? null : Border.all(color: OrdoColors.assistantLine),
        boxShadow: light ? OrdoShadows.raised : null,
      ),
      child: Row(
        children: [
          Pressable(
            semanticLabel: l10n.aiPhoto,
            onPressed: onPhoto,
            child: SizedBox.square(
              dimension: 48,
              child: Icon(
                OrdoIcons.photoCameraOutlined,
                color: light
                    ? OrdoColors.primary
                    : AssistantSkin.of(context).muted,
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focus,
              textInputAction: TextInputAction.send,
              onSubmitted: onSend,
              cursorColor: light
                  ? OrdoColors.primary
                  : AssistantSkin.of(context).glow,
              style: OrdoTypography.callout.copyWith(
                color: light ? null : OrdoColors.onGraphite,
              ),
              decoration: InputDecoration(
                filled: false,
                isCollapsed: true,
                constraints: const BoxConstraints(),
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: light ? l10n.aiReportAsk : l10n.aiHint,
                hintStyle: OrdoTypography.callout.copyWith(
                  color: light
                      ? OrdoColors.muted
                      : AssistantSkin.of(context).muted,
                ),
              ),
            ),
          ),
          // Пусто — микрофон, есть текст — отправить.
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (context, value, _) {
              final typed = value.text.trim().isNotEmpty;
              return Pressable(
                semanticLabel: typed
                    ? l10n.aiSend
                    : listening
                    ? l10n.aiMicStop
                    : l10n.aiMic,
                onPressed: typed ? () => onSend(controller.text) : onMic,
                child: SizedBox.square(
                  dimension: 48,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: light || listening
                          ? OrdoColors.accent
                          : AssistantSkin.of(context).glow,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      typed
                          ? OrdoIcons.arrowUpward
                          : listening
                          ? OrdoIcons.stop
                          : OrdoIcons.micNone,
                      color: OrdoColors.graphite,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
