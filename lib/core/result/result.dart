import 'package:meta/meta.dart';
import 'package:ordo/core/result/failure.dart';

export 'package:ordo/core/result/failure.dart';

/// Результат операции, которая может закончиться ожидаемой ошибкой.
///
/// Исключения оставляем для ошибок программиста и сбоев среды. Всё, что
/// случается в нормальной работе (неверный IMEI, нехватка остатка), идёт
/// через [Result], чтобы вызывающий код не мог забыть обработать ошибку.
///
/// [F] — конкретный тип ошибки: так `switch` по ней остаётся исчерпывающим.
@immutable
sealed class Result<T, F extends Failure> {
  const new();

  bool get isOk => this is Ok<T, F>;

  bool get isErr => this is Err<T, F>;

  /// Значение при успехе, иначе `null`.
  T? get valueOrNull => switch (this) {
    Ok(:final value) => value,
    Err() => null,
  };

  /// Ошибка при неудаче, иначе `null`.
  F? get failureOrNull => switch (this) {
    Ok() => null,
    Err(:final failure) => failure,
  };

  /// Сводит оба исхода к одному значению.
  R fold<R>(R Function(T value) onOk, R Function(F failure) onErr) =>
      switch (this) {
        Ok(:final value) => onOk(value),
        Err(:final failure) => onErr(failure),
      };

  /// Преобразует значение при успехе, ошибку пропускает как есть.
  Result<R, F> map<R>(R Function(T value) transform) => switch (this) {
    Ok(:final value) => Ok(transform(value)),
    Err(:final failure) => Err(failure),
  };

  /// Продолжает цепочку операций, каждая из которых может упасть.
  Result<R, F> flatMap<R>(Result<R, F> Function(T value) next) =>
      switch (this) {
        Ok(:final value) => next(value),
        Err(:final failure) => Err(failure),
      };
}

/// Успешный исход.
final class Ok<T, F extends Failure> extends Result<T, F> {
  const new(this.value);

  final T value;

  @override
  bool operator ==(Object other) => other is Ok<T, F> && other.value == value;

  @override
  int get hashCode => Object.hash(Ok, value);

  @override
  String toString() => 'Ok($value)';
}

/// Исход с ожидаемой ошибкой.
final class Err<T, F extends Failure> extends Result<T, F> {
  const new(this.failure);

  final F failure;

  @override
  bool operator ==(Object other) =>
      other is Err<T, F> && other.failure == failure;

  @override
  int get hashCode => Object.hash(Err, failure);

  @override
  String toString() => 'Err($failure)';
}
