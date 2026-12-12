import 'dart:async';

import 'package:logging/logging.dart';
import 'package:ordo/features/assistant/domain/speech_input.dart';
import 'package:speech_to_text/speech_to_text.dart';

final _log = Logger('speech');

/// Распознавание речи Android и iOS. Звук магазина нигде не сохраняем.
class DeviceSpeechInput implements SpeechInput {
  final _speech = SpeechToText();
  StreamController<SpeechEvent>? _events;
  String _heard = '';

  @override
  Stream<SpeechEvent> listen() {
    unawaited(_events?.close());
    final events = _events = StreamController<SpeechEvent>();
    _heard = '';
    unawaited(_start(events));
    return events.stream;
  }

  Future<void> _start(StreamController<SpeechEvent> events) async {
    try {
      final ready = await _speech.initialize(
        onStatus: (status) {
          // «done» приходит и без результата: человек промолчал.
          if (status == SpeechToText.doneStatus) _finish();
        },
        onError: (error) {
          _log.fine('Речь: ${error.errorMsg}');
          if (error.errorMsg.contains('permission')) {
            _events?.add(const SpeechDenied());
          }
          _finish();
        },
      );
      if (events.isClosed || !identical(events, _events)) return;
      if (!ready) {
        events.add(const SpeechDenied());
        await _close();
        return;
      }
      await _speech.listen(
        onResult: (result) {
          _heard = result.recognizedWords;
          if (result.finalResult) {
            _finish();
          } else {
            _events?.add(SpeechWords(_heard, done: false));
          }
        },
        listenOptions: SpeechListenOptions(
          localeId: 'ru_RU',
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
        ),
      );
    } on Object catch (error, stack) {
      _log.warning('Микрофон не запустился', error, stack);
      events.add(const SpeechDenied());
      await _close();
    }
  }

  void _finish() {
    _events?.add(SpeechWords(_heard, done: true));
    unawaited(_close());
  }

  Future<void> _close() async {
    final events = _events;
    _events = null;
    await events?.close();
  }

  @override
  Future<void> stop() async {
    await _speech.stop();
    // Телефон может не прислать итог: отдаём то, что уже расслышали.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    _finish();
  }

  @override
  Future<void> cancel() async {
    await _close();
    await _speech.cancel();
  }
}
