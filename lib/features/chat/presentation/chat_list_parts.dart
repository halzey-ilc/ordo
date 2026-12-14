import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// «Вниз» и сколько сообщений накопилось, пока читали старое.
class DownButton extends StatelessWidget {
  const new({
    required this.shown,
    required this.held,
    required this.palette,
    required this.onTap,
    super.key,
  });

  final bool shown;
  final int held;
  final ChatPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !shown,
    child: AnimatedScale(
      scale: shown ? 1 : 0,
      duration: OrdoMotion.of(context, OrdoMotion.fast),
      curve: OrdoMotion.curve,
      child: Pressable(
        semanticLabel: AppLocalizations.of(context).chatToBottom,
        onPressed: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              width: OrdoSizes.minTouchTarget,
              height: OrdoSizes.minTouchTarget,
              decoration: BoxDecoration(
                color: palette.bar,
                shape: BoxShape.circle,
                boxShadow: OrdoShadows.raised,
              ),
              child: Icon(OrdoIcons.expandMore, color: palette.action),
            ),
            if (held > 0)
              Positioned(top: -8, child: OrdoCounter(held, accent: true)),
          ],
        ),
      ),
    ),
  );
}

/// Место под фото автора слева: в группе видно, кто пишет.
class WithAvatar extends StatelessWidget {
  const new({
    required this.message,
    required this.show,
    required this.child,
    super.key,
  });

  /// `null` — чат на двоих или своё сообщение, фото не нужно.
  final ChatMessage? message;
  final bool show;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    if (message == null) return child;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          width: 40,
          child: show
              ? Align(
                  alignment: Alignment.bottomLeft,
                  child: PersonAvatar(
                    message.senderName ?? '?',
                    path: message.senderAvatar,
                    size: 34,
                  ),
                )
              : null,
        ),
        Expanded(child: child),
      ],
    );
  }
}
