import 'package:meta/meta.dart';
import 'package:ordo/features/assistant/domain/assistant_result.dart';

/// С чем помощник встречает: касса и заказ, который пора сделать.
@immutable
final class AssistantBriefing {
  const new({this.name, this.cashOk, this.orders = const []});

  /// Имя без фамилии.
  final String? name;

  /// `null` — сказать нечего: продаж не было или это видит только владелец.
  final bool? cashOk;

  /// Самые срочные первыми.
  final List<OrderLine> orders;
}

/// До какого часа отложить: ближайшие 18:00, до которых есть хотя бы час.
DateTime holdUntil(DateTime now) {
  final today = DateTime(now.year, now.month, now.day, 18);
  return now.add(const Duration(hours: 1)).isAfter(today)
      ? DateTime(now.year, now.month, now.day + 1, 18)
      : today;
}
