import 'package:meta/meta.dart';

/// Цветовая тема переписки.
enum ChatTint { mint, sky, lavender, rose, apricot, sand, night }

/// Рисунок на фоне переписки.
enum ChatPattern { things, ornament, waves, stars, dots, plain }

/// Скругление пузырей.
enum ChatCorners { soft, medium, strict }

/// Как выглядит переписка на этом телефоне. Собеседник своё оформление
/// выбирает сам, поэтому на сервер оно не уходит.
@immutable
final class ChatLook {
  const new({
    this.tint = ChatTint.mint,
    this.pattern = ChatPattern.things,
    this.corners = ChatCorners.soft,
    this.textSize = defaultTextSize,
  });

  factory fromJson(Map<String, Object?> json) => ChatLook(
    tint: ChatTint.values.asNameMap()[json['tint']] ?? ChatTint.mint,
    pattern:
        ChatPattern.values.asNameMap()[json['pattern']] ?? ChatPattern.things,
    corners:
        ChatCorners.values.asNameMap()[json['corners']] ?? ChatCorners.soft,
    textSize: switch (json['text']) {
      final num size => size.toDouble().clamp(textSizes.first, textSizes.last),
      _ => defaultTextSize,
    },
  );

  static const defaultTextSize = 16.0;

  /// Ступени размера текста: мельче 14 не прочесть, крупнее 22 в пузырь
  /// помещается по два слова.
  static const List<double> textSizes = [14, 15, 16, 17, 18, 20, 22];

  final ChatTint tint;
  final ChatPattern pattern;
  final ChatCorners corners;
  final double textSize;

  ChatLook copyWith({
    ChatTint? tint,
    ChatPattern? pattern,
    ChatCorners? corners,
    double? textSize,
  }) => ChatLook(
    tint: tint ?? this.tint,
    pattern: pattern ?? this.pattern,
    corners: corners ?? this.corners,
    textSize: textSize ?? this.textSize,
  );

  Map<String, Object?> toJson() => {
    'tint': tint.name,
    'pattern': pattern.name,
    'corners': corners.name,
    'text': textSize,
  };

  @override
  bool operator ==(Object other) =>
      other is ChatLook &&
      other.tint == tint &&
      other.pattern == pattern &&
      other.corners == corners &&
      other.textSize == textSize;

  @override
  int get hashCode => Object.hash(tint, pattern, corners, textSize);
}

/// Общее оформление и отдельные чаты, которым выбрали своё.
@immutable
final class ChatLooks {
  const new({this.common = const ChatLook(), this.own = const {}});

  factory fromJson(Map<String, Object?> json) => ChatLooks(
    common: switch (json['common']) {
      final Map<String, Object?> look => ChatLook.fromJson(look),
      _ => const ChatLook(),
    },
    own: {
      if (json['own'] case final Map<String, Object?> chats)
        for (final MapEntry(:key, :value) in chats.entries)
          if (value case final Map<String, Object?> look)
            key: ChatLook.fromJson(look),
    },
  );

  final ChatLook common;
  final Map<String, ChatLook> own;

  ChatLook of(String? chatId) => own[chatId] ?? common;

  /// Меняет общее оформление или, с [chatId], одного чата.
  ChatLooks put(ChatLook look, {String? chatId}) => chatId == null
      ? ChatLooks(common: look, own: own)
      : ChatLooks(common: common, own: {...own, chatId: look});

  /// Чат снова выглядит как все.
  ChatLooks reset(String chatId) =>
      ChatLooks(common: common, own: {...own}..remove(chatId));

  Map<String, Object?> toJson() => {
    'common': common.toJson(),
    'own': {
      for (final MapEntry(:key, :value) in own.entries) key: value.toJson(),
    },
  };
}

/// То, что чат помнит только на этом телефоне: оформление, черновики,
/// быстрые ответы.
abstract interface class ChatLocalStore {
  /// Сохранённое под [name]; `null` — ещё не сохраняли.
  Future<Object?> read(String name);
  Future<void> write(String name, Object? json);
}
