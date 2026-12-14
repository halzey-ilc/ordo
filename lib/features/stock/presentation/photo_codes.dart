import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;
import 'dart:ui' show Rect, Size;

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:ordo/features/stock/domain/imei.dart';
import 'package:ordo/features/stock/domain/match_variant.dart';
import 'package:ordo/features/stock/domain/scan_reader.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/stock_repository.dart';

/// Что прочиталось с фото: IMEI, штрихкоды и весь текст наклейки.
@immutable
final class PhotoCodes {
  const new({
    required this.path,
    required this.imeis,
    required this.barcodes,
    required this.text,
    this.lines = const [],
    this.size = Size.zero,
  });

  final String path;
  final List<Imei> imeis;

  /// Штрихкоды, кроме тех, что сами IMEI.
  final List<String> barcodes;
  final String text;

  /// Строки наклейки и где они на снимке, в его пикселях.
  final List<({String text, Rect box})> lines;
  final Size size;

  /// Рамки прочитанного в долях снимка: строки с IMEI и с моделью. Пусто —
  /// размер снимка не сошёлся с разметкой, врать рамкой нельзя.
  List<Rect> marks(StockVariant? variant) {
    if (size.isEmpty) return const [];
    final words = [
      if (variant != null) ...[
        variant.productName.toLowerCase(),
        ...RegExp(
          r'\d{2,4}(?=\s?(гб|gb))',
          caseSensitive: false,
        ).allMatches(variant.variantName).map((m) => '${m[0]}gb'),
      ],
    ];
    final boxes = [
      for (final (:text, :box) in lines)
        if (Imei.findAll(text).isNotEmpty ||
            words.any(
              (w) =>
                  text.toLowerCase().contains(w) ||
                  text.toLowerCase().replaceAll(' ', '').contains(w),
            ))
          Rect.fromLTRB(
            box.left / size.width,
            box.top / size.height,
            box.right / size.width,
            box.bottom / size.height,
          ),
    ];
    final fits = boxes.every(
      (b) => b.left >= 0 && b.top >= 0 && b.right <= 1 && b.bottom <= 1,
    );
    return fits ? boxes : const [];
  }

  /// Все коды для поиска товара: сначала IMEI, они точнее.
  List<String> get codes => [for (final i in imeis) i.value, ...barcodes];
}

/// Модель с наклейки: по штрихкоду, иначе по тексту. `null` — не узнали.
Future<StockVariant?> variantFromPhoto(
  StockRepository repo,
  PhotoCodes photo,
) async {
  for (final code in photo.barcodes) {
    if (await repo.lookup(code) case VariantMatch(:final variant)
        when variant.isSerial) {
      return variant;
    }
  }
  return matchVariant(photo.text, await repo.searchVariants('', serial: true));
}

/// Снимок камерой или из галереи: коды и текст читаются на телефоне, без
/// сети. `null` — отмена.
Future<PhotoCodes?> pickPhotoCodes(ImageSource source) async {
  final photo = await ImagePicker().pickImage(
    source: source,
    // Цифры на наклейке мелкие: больше пикселей — меньше ошибок.
    maxWidth: 2400,
    maxHeight: 2400,
    imageQuality: 92,
    requestFullMetadata: false,
  );
  return photo == null ? null : await readPhotoCodes(photo.path);
}

/// В браузере нет распознавания текста: показываем снимок, а поля человек
/// заполняет сам.
Future<PhotoCodes> _previewOnly(String path) async {
  await File(path).writeAsBytes(await XFile(path).readAsBytes());
  return PhotoCodes(path: path, imeis: const [], barcodes: const [], text: '');
}

/// Размер снимка так, как его показывает экран: с учётом поворота.
Future<Size> _sizeOf(String path) async {
  final codec = await ui.instantiateImageCodecFromBuffer(
    await ui.ImmutableBuffer.fromFilePath(path),
  );
  try {
    final image = (await codec.getNextFrame()).image;
    final size = Size(image.width.toDouble(), image.height.toDouble());
    image.dispose();
    return size;
  } finally {
    codec.dispose();
  }
}

Future<PhotoCodes> readPhotoCodes(String path) async {
  if (kIsWeb) return await _previewOnly(path);
  final recognizer = TextRecognizer();
  final scanner = MobileScannerController(autoStart: false);
  try {
    final text = await recognizer.processImage(InputImage.fromFilePath(path));
    final capture = await scanner.analyzeImage(path);
    final codes = {
      for (final b in capture?.barcodes ?? const <Barcode>[])
        if (b.rawValue?.trim() case final code? when isPlausibleCode(code))
          code,
    };
    final imeis = <String, Imei>{};
    for (final code in codes) {
      if (Imei.parse(code).valueOrNull case final imei?) {
        imeis[imei.value] = imei;
      }
    }
    for (final imei in Imei.findAll(text.text)) {
      imeis[imei.value] = imei;
    }
    return PhotoCodes(
      path: path,
      imeis: imeis.values.toList(),
      barcodes: [
        for (final code in codes)
          if (!imeis.containsKey(code)) code,
      ],
      text: text.text,
      lines: [
        for (final block in text.blocks)
          for (final line in block.lines)
            (text: line.text, box: line.boundingBox),
      ],
      size: await _sizeOf(path),
    );
  } finally {
    await recognizer.close();
    await scanner.dispose();
  }
}
