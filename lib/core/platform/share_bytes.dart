import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Отдаёт файл в WhatsApp, Telegram, почту или «Файлы».
Future<void> shareBytes(
  List<int> bytes,
  String name, {
  required String mimeType,
}) async {
  if (kIsWeb) {
    // Диска нет: браузеру отдаём сами данные, он предложит их сохранить.
    final data = Uint8List.fromList(bytes);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(data, name: name, mimeType: mimeType)],
        fileNameOverrides: [name],
      ),
    );
    return;
  }
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path, mimeType: mimeType)]),
  );
}
