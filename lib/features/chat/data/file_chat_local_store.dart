import 'dart:convert';
import 'dart:io';

import 'package:logging/logging.dart';
import 'package:ordo/features/chat/domain/chat_look.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final _log = Logger('chat.local');

/// Небольшие JSON-файлы в папке приложения.
final class FileChatLocalStore implements ChatLocalStore {
  const new();

  Future<File> _file(String name) async => File(
    p.join((await getApplicationSupportDirectory()).path, 'chat_$name.json'),
  );

  @override
  Future<Object?> read(String name) async {
    try {
      final file = await _file(name);
      if (!file.existsSync()) return null;
      return jsonDecode(await file.readAsString());
    } on Exception catch (e, stack) {
      // Испорченный файл оформления — не повод не открыть чат.
      _log.warning('Не прочитан chat_$name', e, stack);
      return null;
    }
  }

  @override
  Future<void> write(String name, Object? json) async {
    final file = await _file(name);
    await file.parent.create(recursive: true);
    // Сначала рядом, потом на место: обрыв не оставит половину файла.
    final draft = File('${file.path}.new');
    await draft.writeAsString(jsonEncode(json), flush: true);
    await draft.rename(file.path);
  }
}
