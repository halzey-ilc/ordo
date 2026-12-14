/// Файлы приложения там, где нет диска (веб-версия, ADR 0018). На телефоне
/// ничего не меняет.
library;

export 'platform_files_io.dart'
    if (dart.library.js_interop) 'platform_files_web.dart';
