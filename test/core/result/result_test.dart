import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/core/result/result.dart';

final class _TestFailure extends Failure {
  const new(this.reason);

  final String reason;

  @override
  String get debugMessage => reason;

  @override
  bool operator ==(Object other) =>
      other is _TestFailure && other.reason == reason;

  @override
  int get hashCode => reason.hashCode;
}

Result<int, _TestFailure> _parsePositive(String s) {
  final value = int.tryParse(s);
  if (value == null || value <= 0) return Err(_TestFailure(s));
  return Ok(value);
}

void main() {
  group('Result', () {
    test('Ok отдаёт значение и не отдаёт ошибку', () {
      final result = _parsePositive('5');
      expect(result.isOk, isTrue);
      expect(result.isErr, isFalse);
      expect(result.valueOrNull, 5);
      expect(result.failureOrNull, isNull);
    });

    test('Err отдаёт ошибку и не отдаёт значение', () {
      final result = _parsePositive('x');
      expect(result.isErr, isTrue);
      expect(result.valueOrNull, isNull);
      expect(result.failureOrNull, const _TestFailure('x'));
    });

    test('map меняет только успешное значение', () {
      expect(
        _parsePositive('5').map((v) => v * 2),
        const Ok<int, _TestFailure>(10),
      );
      expect(
        _parsePositive('-1').map((v) => v * 2),
        const Err<int, _TestFailure>(_TestFailure('-1')),
      );
    });

    test('flatMap останавливается на первой ошибке', () {
      final chained = _parsePositive('5')
          .flatMap((v) => _parsePositive('${v - 10}'));
      expect(chained.failureOrNull, const _TestFailure('-5'));
    });

    test('fold сводит оба исхода', () {
      String describe(Result<int, _TestFailure> r) =>
          r.fold((v) => 'ok $v', (f) => 'err ${f.reason}');
      expect(describe(_parsePositive('3')), 'ok 3');
      expect(describe(_parsePositive('0')), 'err 0');
    });

    test('switch по Result исчерпывающий', () {
      final result = _parsePositive('7');
      final text = switch (result) {
        Ok(:final value) => 'value $value',
        Err(:final failure) => 'failure ${failure.reason}',
      };
      expect(text, 'value 7');
    });

    test('toString ошибки содержит отладочное описание', () {
      expect(const _TestFailure('boom').toString(), contains('boom'));
    });
  });
}
