import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/presentation/chat_screen.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Покупатель пишет магазину: найти или создать чат на сервере и открыть.
/// [orderId] — бронь, о которой речь, магазин увидит её в чате.
Future<void> openShopChat(
  BuildContext context,
  WidgetRef ref, {
  required String orgId,
  required String shopName,
  String? orderId,
}) async {
  final l10n = AppLocalizations.of(context);
  final result = await ref
      .read(chatRepositoryProvider)
      .openShopChat(orgId, orderId: orderId);
  if (!context.mounted) return;
  switch (result) {
    case Ok(:final value):
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChatScreen(chatId: value, fallbackTitle: shopName),
        ),
      );
    case Err(:final failure):
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(chatErrorText(l10n, failure))));
  }
}
