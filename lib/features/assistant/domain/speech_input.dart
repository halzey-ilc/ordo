/// Что случилось во время диктовки.
sealed class SpeechEvent {
  const new();
}

/// Слова, расслышанные к этому моменту. [done] — человек закончил.
final class SpeechWords extends SpeechEvent {
  const new(this.text, {required this.done});

  final String text;
  final bool done;
}

/// Нет микрофона, разрешения или службы распознавания.
final class SpeechDenied extends SpeechEvent {
  const new();
}

/// Голос в текст средствами телефона.
abstract interface class SpeechInput {
  /// Слушает до паузы или [stop]. Поток закрывается сам.
  Stream<SpeechEvent> listen();

  /// Закончить и отдать то, что расслышал.
  Future<void> stop();

  /// Бросить: текст не нужен.
  Future<void> cancel();
}
