import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ordo/features/chat/chat.dart';
import 'package:ordo/features/onboarding/onboarding.dart';

/// Написать магазину из Маркета. Гостю сначала нужен аккаунт: иначе магазину
/// некому ответить.
Future<void> writeToShop(
  BuildContext context,
  WidgetRef ref, {
  required String orgId,
  required String shopName,
}) async {
  if (!await requireAccount(context, ref, AccountReason.chat)) return;
  if (!context.mounted) return;
  await openShopChat(context, ref, orgId: orgId, shopName: shopName);
}
