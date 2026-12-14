import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat_look.dart';
import 'package:ordo/features/chat/presentation/chat_skin.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return x > y ? (x + 0.05) / (y + 0.05) : (y + 0.05) / (x + 0.05);
}

void main() {
  test('текст читается в каждой теме на обоих пузырях', () {
    final palettes = {
      for (final tint in ChatTint.values) tint.name: chatTintPalette(tint),
      'moon': ChatPalette.moon,
    };
    for (final MapEntry(:key, value: p) in palettes.entries) {
      for (final ground in [p.mine, p.mineEnd, p.other, p.bar, p.field]) {
        for (final ink in [p.text, p.dim, p.action]) {
          expect(
            _contrast(ink, ground),
            greaterThanOrEqualTo(4.5),
            reason: key,
          );
        }
      }
    }
  });

  test('оформление переживает запись в файл', () {
    const own = ChatLook(
      tint: ChatTint.rose,
      pattern: ChatPattern.waves,
      corners: ChatCorners.strict,
      textSize: 20,
    );
    final looks = const ChatLooks()
        .put(const ChatLook(tint: ChatTint.sky))
        .put(own, chatId: 'c1');
    final back = ChatLooks.fromJson(
      jsonDecode(jsonEncode(looks.toJson())) as Map<String, Object?>,
    );
    expect(back.of('c1'), own);
    expect(back.of('c2').tint, ChatTint.sky);
    expect(back.reset('c1').of('c1').tint, ChatTint.sky);
  });

  test('испорченный файл и чужие значения дают обычный вид', () {
    expect(
      ChatLook.fromJson(const {'tint': 'acid', 'text': 900}),
      const ChatLook(textSize: 22),
    );
    expect(ChatLooks.fromJson(const {'own': 3}).common, const ChatLook());
  });

  test('инкогнито всегда ночное, размер текста свой', () {
    final skin = ChatSkin.of(
      const ChatLook(tint: ChatTint.rose, textSize: 20),
      incognito: true,
    );
    expect(skin.palette, ChatPalette.moon);
    expect(skin.textSize, 20);
  });
}
