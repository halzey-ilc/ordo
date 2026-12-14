import 'dart:io';

/// На телефоне файлы настоящие, подменять нечего.
void setupPlatformFiles() {}

/// Адрес файла для проигрывателя.
Uri mediaUri(File file, String mimeType) => file.uri;
