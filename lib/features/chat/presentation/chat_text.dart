import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/share/whatsapp.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/chat/domain/chat.dart';

/// Что в тексте можно нажать.
enum ChatTextPart { plain, link, phone, mention }

/// Делит текст на обычный, ссылки, номера и обращения через «@».
List<(ChatTextPart, String)> chatTextParts(
  String text,
  List<ChatMention> mentions,
) {
  final names = [
    // Длинное имя раньше: «@Айбек Т» не должен съесть «@Айбек».
    for (final m in [
      ...mentions,
    ]..sort((a, b) => b.name.length - a.name.length))
      RegExp.escape('@${m.name}'),
  ];
  final pattern = RegExp(
    [
      r'(?<link>(?:https?://|www\.)[^\s<>]+[^\s<>.,!?;:)])',
      // Кыргызский номер: 0555 12 34 56 или +996 555 123 456. Цифры IMEI
      // и цены сюда не попадают.
      r'(?<phone>(?<!\d)(?:\+?996|0)(?:[\s\-()]*\d){9}(?!\d))',
      if (names.isNotEmpty) '(?<mention>${names.join('|')})',
    ].join('|'),
  );
  final parts = <(ChatTextPart, String)>[];
  var from = 0;
  for (final m in pattern.allMatches(text)) {
    if (m.start > from) {
      parts.add((ChatTextPart.plain, text.substring(from, m.start)));
    }
    parts.add((
      m.namedGroup('link') != null
          ? ChatTextPart.link
          : m.namedGroup('phone') != null
          ? ChatTextPart.phone
          : ChatTextPart.mention,
      m[0]!,
    ));
    from = m.end;
  }
  if (from < text.length) {
    parts.add((ChatTextPart.plain, text.substring(from)));
  }
  return parts;
}

/// Сообщение из одних эмодзи, не больше трёх: рисуем крупно и без пузыря.
bool isJumboText(String text) {
  final signs = text.trim().characters.where((c) => c.trim().isNotEmpty);
  return signs.isNotEmpty &&
      signs.length <= 3 &&
      signs.every((c) => _isPicture(c.runes.first));
}

/// Блоки Юникода с рисунками: предметы, лица, флаги и старые символы.
bool _isPicture(int rune) =>
    rune >= 0x1F000 && rune <= 0x1FAFF || rune >= 0x2600 && rune <= 0x27BF;

/// Текст сообщения: ссылки открываются, по номеру можно позвонить.
class ChatText extends StatefulWidget {
  const new({
    required this.text,
    required this.style,
    required this.action,
    this.mentions = const [],
    this.tail,
    super.key,
  });

  final String text;
  final TextStyle style;

  /// Цвет того, что можно нажать.
  final Color action;
  final List<ChatMention> mentions;

  /// Пустое место под время в конце последней строки.
  final InlineSpan? tail;

  @override
  State<ChatText> createState() => _ChatTextState();
}

class _ChatTextState extends State<ChatText> {
  final _taps = <TapGestureRecognizer>[];
  late List<InlineSpan> _spans;

  @override
  void initState() {
    super.initState();
    _build();
  }

  @override
  void didUpdateWidget(ChatText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text ||
        old.action != widget.action ||
        old.mentions.length != widget.mentions.length) {
      _clear();
      _build();
    }
  }

  void _build() {
    _spans = [
      for (final (part, text) in chatTextParts(widget.text, widget.mentions))
        switch (part) {
          ChatTextPart.plain => TextSpan(text: text),
          ChatTextPart.mention => TextSpan(
            text: text,
            style: TextStyle(
              color: widget.action,
              fontWeight: OrdoTypography.semibold,
            ),
          ),
          ChatTextPart.link => _tappable(text, () => unawaited(openLink(text))),
          ChatTextPart.phone => _tappable(
            text,
            () => unawaited(callPhone(text)),
          ),
        },
    ];
  }

  TextSpan _tappable(String text, VoidCallback onTap) {
    final tap = TapGestureRecognizer()..onTap = onTap;
    _taps.add(tap);
    return TextSpan(
      text: text,
      recognizer: tap,
      style: TextStyle(
        color: widget.action,
        decoration: TextDecoration.underline,
        decorationColor: widget.action.withValues(alpha: 0.4),
      ),
    );
  }

  void _clear() {
    for (final tap in _taps) {
      tap.dispose();
    }
    _taps.clear();
  }

  @override
  void dispose() {
    _clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(children: [..._spans, ?widget.tail]),
    style: widget.style,
  );
}
