import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Снимок наклейки или коробки → IMEI. Распознавание идёт на телефоне
/// (ML Kit, латиница): без сети, фото никуда не уходит и не сохраняется.
///
/// Возвращает найденные IMEI по порядку: на коробке двухсимочного телефона
/// их два. Пустой список — отмена или ничего не нашлось (экран уже сказал
/// об этом пользователю).
Future<List<Imei>> readImeisFromPhoto(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final photo = await ImagePicker().pickImage(
    source: ImageSource.camera,
    // Цифры на наклейке мелкие: больше пикселей — меньше ошибок.
    maxWidth: 2400,
    maxHeight: 2400,
    imageQuality: 92,
    requestFullMetadata: false,
  );
  if (photo == null) return const [];

  final recognizer = TextRecognizer();
  try {
    final text = await recognizer.processImage(
      InputImage.fromFilePath(photo.path),
    );
    final found = Imei.findAll(text.text);
    if (found.isEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.ocrNotFound)));
    }
    return found;
  } on Object {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.ocrFailed)));
    return const [];
  } finally {
    await recognizer.close();
  }
}

/// Кнопка «IMEI с наклейки» для экранов со сканером.
class OcrImeiButton extends StatelessWidget {
  const new({required this.onImeis, this.dark = false, super.key});

  /// Найденные IMEI, не пустой список.
  final Future<void> Function(List<Imei> imeis) onImeis;

  /// На тёмном фоне камеры.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      tooltip: l10n.ocrButton,
      icon: Icon(
        Icons.document_scanner_outlined,
        color: dark ? OrdoColors.onGraphite : null,
      ),
      onPressed: () async {
        final found = await readImeisFromPhoto(context);
        if (found.isNotEmpty) await onImeis(found);
      },
    );
  }
}
