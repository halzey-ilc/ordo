import 'dart:convert';
import 'dart:io';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

/// Подменяет файловую систему памятью браузера: остальной код пишет и
/// читает файлы как на телефоне и про веб не знает.
void setupPlatformFiles() {
  PathProviderPlatform.instance = _WebPaths();
  IOOverrides.global = _WebFiles();
}

/// Проигрыватель браузера берёт данные только по адресу.
Uri mediaUri(File file, String mimeType) =>
    Uri.dataFromBytes(file.readAsBytesSync(), mimeType: mimeType);

@JS('localStorage.getItem')
external JSString? _getItem(JSString key);

@JS('localStorage.setItem')
external void _setItem(JSString key, JSString value);

@JS('localStorage.removeItem')
external void _removeItem(JSString key);

const _keep = '/support';

final class _WebPaths extends PathProviderPlatform {
  @override
  Future<String?> getApplicationSupportPath() async => _keep;

  @override
  Future<String?> getApplicationDocumentsPath() async => '/documents';

  @override
  Future<String?> getTemporaryPath() async => '/tmp';
}

final class _WebFiles extends IOOverrides {
  @override
  File createFile(String path) => _WebFile(path);

  @override
  Directory createDirectory(String path) => _WebDirectory(path);
}

typedef _Entry = ({Uint8List bytes, DateTime modified});

/// Фото и отчёты живут до закрытия вкладки: сервер отдаст их снова.
final _memory = <String, _Entry>{};

/// Мелкие настройки из [_keep] переживают закрытие: они в localStorage.
_Entry? _read(String path) {
  final ready = _memory[path];
  if (ready != null || !path.startsWith(_keep)) return ready;
  final saved = _getItem('ordo:$path'.toJS)?.toDart;
  if (saved == null) return null;
  return _memory[path] = (bytes: base64Decode(saved), modified: DateTime(2000));
}

void _write(String path, List<int> bytes) {
  _memory[path] = (bytes: Uint8List.fromList(bytes), modified: DateTime.now());
  if (path.startsWith(_keep)) {
    _setItem('ordo:$path'.toJS, base64Encode(bytes).toJS);
  }
}

void _delete(String path) {
  _memory.remove(path);
  if (path.startsWith(_keep)) _removeItem('ordo:$path'.toJS);
}

/// Только то, чем пользуется приложение. Остальное — явная ошибка.
final class _WebFile implements File {
  const new(this.path);

  @override
  final String path;

  Uint8List get _bytes {
    final entry = _read(path);
    if (entry == null) throw PathNotFoundException(path, const OSError());
    return entry.bytes;
  }

  @override
  Uri get uri => Uri.parse(path);

  @override
  Directory get parent =>
      _WebDirectory(path.substring(0, path.lastIndexOf('/')));

  @override
  bool existsSync() => _read(path) != null;

  @override
  Future<bool> exists() async => existsSync();

  @override
  Future<File> create({bool recursive = false, bool exclusive = false}) async {
    if (!existsSync()) _write(path, const []);
    return this;
  }

  @override
  Uint8List readAsBytesSync() => _bytes;

  @override
  Future<Uint8List> readAsBytes() async => _bytes;

  @override
  Future<String> readAsString({Encoding encoding = utf8}) async =>
      encoding.decode(_bytes);

  @override
  Future<int> length() async => _bytes.length;

  @override
  int lengthSync() => _bytes.length;

  @override
  DateTime lastModifiedSync() => _read(path)?.modified ?? DateTime(2000);

  @override
  Future<File> writeAsBytes(
    List<int> bytes, {
    FileMode mode = FileMode.write,
    bool flush = false,
  }) async {
    _write(path, bytes);
    return this;
  }

  @override
  Future<File> writeAsString(
    String contents, {
    FileMode mode = FileMode.write,
    Encoding encoding = utf8,
    bool flush = false,
  }) async {
    _write(path, encoding.encode(contents));
    return this;
  }

  @override
  Future<File> rename(String newPath) async {
    _write(newPath, _bytes);
    _delete(path);
    return _WebFile(newPath);
  }

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) async {
    _delete(path);
    return this;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _WebDirectory implements Directory {
  const new(this.path);

  @override
  final String path;

  Iterable<String> get _inside =>
      _memory.keys.where((k) => k.startsWith('$path/'));

  @override
  Directory get absolute => this;

  @override
  bool existsSync() => _inside.isNotEmpty;

  @override
  Future<bool> exists() async => existsSync();

  @override
  Future<Directory> create({bool recursive = false}) async => this;

  @override
  Stream<FileSystemEntity> list({
    bool recursive = false,
    bool followLinks = true,
  }) => Stream.fromIterable([for (final k in _inside.toList()) _WebFile(k)]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
