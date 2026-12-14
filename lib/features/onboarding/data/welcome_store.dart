import 'dart:io';

import 'package:ordo/features/onboarding/domain/welcome_repository.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Помнит файлом-меткой, как и вступление помощника. В локальную базу не
/// кладём: она стирается при выходе, а приветствие нужно один раз.
class WelcomeStore implements WelcomeRepository {
  const new();

  Future<File> _file() async => File(
    p.join((await getApplicationSupportDirectory()).path, 'welcome_seen'),
  );

  @override
  Future<bool> isSeen() async => (await _file()).existsSync();

  @override
  Future<void> markSeen() async {
    await (await _file()).create(recursive: true);
  }
}
