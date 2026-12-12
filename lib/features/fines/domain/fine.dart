import 'package:meta/meta.dart';
import 'package:ordo/core/money/money.dart';
import 'package:ordo/core/result/result.dart';

/// За что штраф.
enum FineReason {
  cashMismatch('cash_mismatch'),
  belowMin('price_below_min'),
  saleCancelled('sale_cancelled'),
  shortage('shortage'),
  late('late'),
  other('other');

  new(this.code);

  /// Значение в базе (`fines.reason`).
  final String code;

  static FineReason fromCode(String? code) =>
      values.where((r) => r.code == code).firstOrNull ?? other;

  /// Причина по виду тревоги: владельцу не нужно выбирать её заново.
  static FineReason fromAlertKind(String kind) => switch (kind) {
    'cash_mismatch' => cashMismatch,
    'price_below_min' || 'discount_over_limit' => belowMin,
    'sale_cancelled_after_payment' => saleCancelled,
    'inventory_shortage' || 'serial_sold_twice' => shortage,
    _ => other,
  };
}

/// Штраф. Сумма и причина не меняются: ошибку отменяют и назначают заново.
@immutable
final class Fine {
  const new({
    required this.id,
    required this.membershipId,
    required this.reason,
    required this.amount,
    required this.createdAt,
    this.memberName,
    this.note,
    this.isCancelled = false,
  });

  final String id;
  final String membershipId;

  /// Имя или телефон. `null` — у продавца на телефоне команды нет.
  final String? memberName;
  final FineReason reason;
  final Money amount;
  final DateTime createdAt;
  final String? note;
  final bool isCancelled;

  /// Сумма действующих: отменённые остаются в истории, но не считаются.
  static Money total(Iterable<Fine> fines) => Money.sum(
    fines.where((f) => !f.isCancelled).map((f) => f.amount),
    Currency.kgs,
  );
}

/// Черновик штрафа. Создаётся только через [create]: неверной суммы нет.
@immutable
final class FineDraft {
  const new _({
    required this.orgId,
    required this.membershipId,
    required this.reason,
    required this.amount,
    this.note,
    this.alertId,
  });

  static Result<FineDraft, FineFailure> create({
    required String orgId,
    required String membershipId,
    required FineReason reason,
    required Money amount,
    String note = '',
    String? alertId,
  }) {
    if (!amount.isPositive || amount > maxAmount) {
      return const Err(FineAmountInvalid());
    }
    final text = note.trim();
    if (text.length > maxNote) return const Err(FineNoteTooLong());
    return Ok(
      FineDraft._(
        orgId: orgId,
        membershipId: membershipId,
        reason: reason,
        amount: amount,
        note: text.isEmpty ? null : text,
        alertId: alertId,
      ),
    );
  }

  /// Тот же предел на сервере (0022_fines.sql): лишний ноль не пройдёт.
  static const maxAmount = Money(10000000, Currency.kgs);
  static const maxNote = 300;

  final String orgId;
  final String membershipId;
  final FineReason reason;
  final Money amount;
  final String? note;

  /// Тревога, из которой назначен штраф: она закрывается вместе с ним.
  final String? alertId;
}

sealed class FineFailure extends Failure {
  const new();
}

final class FineAmountInvalid extends FineFailure {
  const new();

  @override
  String get debugMessage => 'Сумма штрафа вне пределов';
}

final class FineNoteTooLong extends FineFailure {
  const new();

  @override
  String get debugMessage => 'Комментарий к штрафу слишком длинный';
}

/// За эту тревогу сотрудник уже оштрафован.
final class FineAlreadyIssued extends FineFailure {
  const new();

  @override
  String get debugMessage => 'Штраф за эту тревогу уже есть';
}
