import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/features/photos/photos.dart';
import 'package:ordo/features/stock/data/stock_providers.dart';
import 'package:ordo/features/stock/domain/stock.dart';
import 'package:ordo/features/stock/domain/unit_story.dart';
import 'package:ordo/features/stock/presentation/photo_codes.dart';
import 'package:ordo/features/stock/presentation/stock_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Снимок этого телефона или его коробки. IMEI на снимке телефон читает
/// сам: совпал — снимок становится доказательством, что коробка та.
Future<void> addUnitPhoto(
  BuildContext context,
  WidgetRef ref,
  SerialUnit unit,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final org = ref.read(currentLocationProvider)?.orgId;
  final store = ref.read(unitPhotoStoreProvider);
  final stock = ref.read(stockRepositoryProvider);
  final source = await pickPhotoSource(context);
  if (source == null || org == null) return;
  final shot = await ImagePicker().pickImage(
    source: source,
    maxWidth: 1600,
    maxHeight: 1600,
    imageQuality: 82,
    requestFullMetadata: false,
  );
  if (shot == null) return;
  var isBox = false;
  try {
    final codes = await readPhotoCodes(shot.path);
    isBox = codes.imeis.any(
      (i) => i.value == unit.imei1 || i.value == unit.imei2,
    );
  } on Object catch (e) {
    // Не прочитали — снимок всё равно полезен, просто без отметки.
    debugPrint('IMEI на фото телефона: $e');
  }
  final path = await store.save('$org/${unit.id}', await shot.readAsBytes());
  await stock.addUnitPhoto(org, unit.id, UnitPhoto(path: path, isBox: isBox));
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(isBox ? l10n.unitPhotoBoxSaved : l10n.unitPhotoSaved),
      ),
    );
}
