import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/features/catalog/domain/product.dart';
import 'package:ordo/features/catalog/presentation/catalog_view_model.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Спрашивает название и создаёт категорию. Возвращает её или `null`.
Future<Category?> showNewCategoryDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  final controller = TextEditingController();
  try {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.catalogNewCategory),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: l10n.catalogCategoryHint),
          onSubmitted: (value) => Navigator.of(context).pop(value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text),
            child: Text(l10n.catalogSave),
          ),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty) return null;
    final result = await ref
        .read(catalogActionsProvider.notifier)
        .addCategory(name);
    return result.valueOrNull;
  } finally {
    controller.dispose();
  }
}
