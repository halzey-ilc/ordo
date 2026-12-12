import 'package:meta/meta.dart';
import 'package:ordo/features/sales/domain/cart.dart';
import 'package:ordo/features/sales/presentation/cashier_view_model.dart';
import 'package:ordo/features/stock/stock.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'cashier_pilot.g.dart';

enum PilotStep { open, search, add, pay, check }

@immutable
final class PilotState {
  const new(this.step, this.variant);

  final PilotStep step;
  final StockVariant variant;

  /// Текст в строке поиска, пока помощник «ищет».
  String? get query =>
      step == PilotStep.search || step == PilotStep.add ? variant.title : null;
}

/// Помощник собирает чек на экране кассы по шагам, человек видит каждый и
/// может прервать касанием. Продажу не проводит: деньги принимает человек.
@Riverpod(keepAlive: true)
class CashierPilot extends _$CashierPilot {
  /// Пауза, за которую успеваешь прочитать шаг.
  static const pause = Duration(milliseconds: 600);

  int _run = 0;

  @override
  PilotState? build() => null;

  Future<void> sell(
    StockVariant variant, {
    String? unitId,
    String? imei,
  }) async {
    final run = ++_run;
    final cashier = ref.read(cashierViewModelProvider.notifier);
    for (final step in PilotStep.values) {
      state = PilotState(step, variant);
      switch (step) {
        case PilotStep.add when unitId != null:
          cashier.addUnit(variant, unitId, imei);
        case PilotStep.add:
          cashier.addVariant(variant);
        case PilotStep.pay:
          cashier.selectMethod(PaymentMethod.cash);
        case PilotStep.open || PilotStep.search || PilotStep.check:
          break;
      }
      await Future<void>.delayed(step == PilotStep.check ? pause * 4 : pause);
      if (run != _run || !ref.mounted) return;
    }
    state = null;
  }

  /// Человек взял управление: то, что уже в чеке, остаётся.
  void stop() {
    _run++;
    state = null;
  }
}
