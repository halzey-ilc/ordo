import 'package:meta/meta.dart';

/// Ожидаемая ошибка домена: неверный ввод, не найдено, конфликт.
///
/// Каждая фича объявляет свою sealed-иерархию поверх [Failure], например
/// `sealed class ImeiFailure extends Failure`. Тогда `switch` по ошибке
/// исчерпывающий, и компилятор не даст забыть новый случай в интерфейсе.
///
/// Текста для пользователя здесь нет: ошибка несёт данные, а сообщение
/// подбирает слой presentation через локализацию.
@immutable
abstract base class Failure {
  const new();

  /// Короткое описание для логов и отладки. Не показывается пользователю.
  String get debugMessage;

  @override
  String toString() => '$runtimeType($debugMessage)';
}
