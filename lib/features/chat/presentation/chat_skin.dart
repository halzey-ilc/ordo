import 'package:flutter/foundation.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat_look.dart';

/// Цвета темы.
ChatPalette chatTintPalette(ChatTint tint) => switch (tint) {
  ChatTint.mint => ChatPalette.mint,
  ChatTint.sky => ChatPalette.sky,
  ChatTint.lavender => ChatPalette.lavender,
  ChatTint.rose => ChatPalette.rose,
  ChatTint.apricot => ChatPalette.apricot,
  ChatTint.sand => ChatPalette.sand,
  ChatTint.night => ChatPalette.night,
};

/// Выбранное оформление, готовое для рисования переписки.
@immutable
final class ChatSkin {
  const new({
    this.palette = ChatPalette.mint,
    this.pattern = ChatPattern.things,
    this.radius = OrdoRadii.lg,
    this.textSize = ChatLook.defaultTextSize,
  });

  /// [incognito]: размер текста и углы остаются свои, а цвета и рисунок
  /// всегда «лунные» — секретный чат нельзя спутать с обычным.
  factory of(ChatLook look, {bool incognito = false}) => ChatSkin(
    palette: incognito ? ChatPalette.moon : chatTintPalette(look.tint),
    pattern: incognito ? ChatPattern.stars : look.pattern,
    radius: switch (look.corners) {
      ChatCorners.soft => OrdoRadii.lg,
      ChatCorners.medium => OrdoRadii.md,
      ChatCorners.strict => OrdoRadii.sm,
    },
    textSize: look.textSize,
  );

  final ChatPalette palette;
  final ChatPattern pattern;
  final double radius;
  final double textSize;
}
