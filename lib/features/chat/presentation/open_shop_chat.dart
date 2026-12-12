import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/chat/data/chat_providers.dart';
import 'package:ordo/features/chat/presentation/chat_screen.dart';
import 'package:ordo/features/chat/presentation/chat_widgets.dart';
import 'package:ordo/l10n/generated/app_localizations.dart';

/// Покупатель пишет магазину: найти или создать чат на сервере и открыть.
/// [orderId] — бронь, о которой речь, магазин увидит её в чате;
/// [message] — первый вопрос, уходит сразу.
Future<void> openShopChat(
  BuildContext context,
  WidgetRef ref, {
  required String orgId,
  required String shopName,
  String? orderId,
  String? message,
}) async {
  final chatId = await askShop(
    context,
    ref,
    orgId: orgId,
    orderId: orderId,
    message: message,
  );
  if (chatId == null || !context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ChatScreen(chatId: chatId, fallbackTitle: shopName),
    ),
  );
}

/// Найти или создать чат с магазином и отправить [message], не открывая
/// переписку. `null` — не получилось, человек уже видит почему.
Future<String?> askShop(
  BuildContext context,
  WidgetRef ref, {
  required String orgId,
  String? orderId,
  String? message,
}) async {
  final l10n = AppLocalizations.of(context);
  final chats = ref.read(chatRepositoryProvider);
  switch (await chats.openShopChat(orgId, orderId: orderId)) {
    case Ok(:final value):
      // Вопрос человек уже видел и подтвердил кнопкой «Спросить».
      if (message != null) await chats.send(value, message);
      return value;
    case Err(:final failure):
      if (!context.mounted) return null;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(chatErrorText(l10n, failure))));
      return null;
  }
}
