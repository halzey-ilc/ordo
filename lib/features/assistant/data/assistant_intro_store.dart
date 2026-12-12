import 'dart:io';

import 'package:ordo/features/assistant/domain/assistant_intro_repository.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Помнит файлами-метками. Отдельная зависимость для настроек ради двух
/// признаков не нужна.
class AssistantIntroStore implements AssistantIntroRepository {
  const new();

  Future<File> _file(String name) async =>
      File(p.join((await getApplicationSupportDirectory()).path, name));

  @override
  Future<bool> isSeen() async => (await _file('intro_seen')).existsSync();

  @override
  Future<void> markSeen() async {
    await (await _file('intro_seen')).create(recursive: true);
  }

  @override
  Future<bool> isTurbo() async => (await _file('ai_turbo')).existsSync();

  @override
  Future<void> setTurbo({required bool value}) async {
    final file = await _file('ai_turbo');
    if (value) {
      await file.create(recursive: true);
    } else if (file.existsSync()) {
      await file.delete();
    }
  }
}
