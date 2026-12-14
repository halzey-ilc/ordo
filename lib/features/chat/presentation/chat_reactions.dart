import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Как отметка нарисована и подписана.
({IconData icon, Color color, String label}) reactionLook(
  AppLocalizations l10n,
  ChatReaction reaction,
) => switch (reaction) {
  ChatReaction.heart => (
    icon: OrdoIcons.favorite,
    color: OrdoColors.reactionHeart,
    label: l10n.reactionHeart,
  ),
  ChatReaction.like => (
    icon: OrdoIcons.thumbUpOutlined,
    color: OrdoColors.reactionLike,
    label: l10n.reactionLike,
  ),
  ChatReaction.done => (
    icon: OrdoIcons.checkCircle,
    color: OrdoColors.reactionDone,
    label: l10n.reactionDone,
  ),
  ChatReaction.fire => (
    icon: OrdoIcons.localFire,
    color: OrdoColors.reactionFire,
    label: l10n.reactionFire,
  ),
  ChatReaction.smile => (
    icon: OrdoIcons.sentimentSmile,
    color: OrdoColors.reactionSmile,
    label: l10n.reactionSmile,
  ),
  ChatReaction.question => (
    icon: OrdoIcons.helpOutline,
    color: OrdoColors.reactionQuestion,
    label: l10n.reactionQuestion,
  ),
};

/// Отметки под текстом сообщения. Касание ставит такую же или снимает свою.
class ReactionChips extends StatelessWidget {
  const new({
    required this.message,
    required this.palette,
    required this.onReact,
    super.key,
  });

  final ChatMessage message;
  final ChatPalette palette;
  final ValueChanged<ChatReaction?>? onReact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sorted = message.reactions.entries.toList()
      ..sort((a, b) => b.value - a.value);
    return Wrap(
      spacing: OrdoSpacing.xs,
      runSpacing: OrdoSpacing.xs,
      children: [
        for (final MapEntry(key: reaction, value: count) in sorted)
          _Chip(
            key: ValueKey(reaction),
            look: reactionLook(l10n, reaction),
            count: count,
            mine: message.myReaction == reaction,
            palette: palette,
            onTap: onReact == null
                ? null
                : () => onReact!(
                    message.myReaction == reaction ? null : reaction,
                  ),
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const new({
    required this.look,
    required this.count,
    required this.mine,
    required this.palette,
    required this.onTap,
    super.key,
  });

  final ({IconData icon, Color color, String label}) look;
  final int count;
  final bool mine;
  final ChatPalette palette;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    // Новая отметка выпрыгивает, а не появляется рывком.
    tween: Tween(begin: 0.4, end: 1),
    duration: OrdoMotion.of(context, OrdoMotion.base),
    curve: Curves.easeOutBack,
    builder: (_, value, child) => Transform.scale(scale: value, child: child),
    child: Semantics(
      button: onTap != null,
      selected: mine,
      label: '${look.label}, $count',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: OrdoMotion.of(context, OrdoMotion.fast),
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: OrdoSpacing.sm),
          decoration: BoxDecoration(
            color: look.color.withValues(alpha: mine ? 0.26 : 0.12),
            borderRadius: OrdoRadii.pillAll,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(look.icon, size: 16, color: look.color),
              const SizedBox(width: OrdoSpacing.xs),
              Text(
                '$count',
                style: OrdoTypography.caption.copyWith(
                  color: palette.text,
                  fontWeight: OrdoTypography.semibold,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Ряд отметок в меню сообщения.
class ReactionPicker extends StatelessWidget {
  const new({required this.selected, required this.onPick, super.key});

  final ChatReaction? selected;

  /// `null` — снять свою.
  final ValueChanged<ChatReaction?> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: OrdoSpacing.screen),
      padding: const EdgeInsets.all(OrdoSpacing.xs),
      decoration: const BoxDecoration(
        color: OrdoColors.surface,
        borderRadius: OrdoRadii.pillAll,
        boxShadow: OrdoShadows.card,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final (i, reaction) in ChatReaction.values.indexed)
            _Pick(
              delay: i,
              look: reactionLook(l10n, reaction),
              on: selected == reaction,
              onTap: () => onPick(selected == reaction ? null : reaction),
            ),
        ],
      ),
    );
  }
}

class _Pick extends StatelessWidget {
  const new({
    required this.delay,
    required this.look,
    required this.on,
    required this.onTap,
  });

  final int delay;
  final ({IconData icon, Color color, String label}) look;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    // Отметки появляются одна за другой.
    duration: OrdoMotion.of(
      context,
      OrdoMotion.fast + Duration(milliseconds: 40 * delay),
    ),
    curve: Curves.easeOutBack,
    builder: (_, value, child) => Transform.scale(scale: value, child: child),
    child: Pressable(
      semanticLabel: look.label,
      onPressed: onTap,
      child: Container(
        width: OrdoSizes.minTouchTarget,
        height: OrdoSizes.minTouchTarget,
        decoration: BoxDecoration(
          color: on
              ? look.color.withValues(alpha: 0.18)
              : OrdoColors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(look.icon, size: 28, color: look.color),
      ),
    ),
  );
}
