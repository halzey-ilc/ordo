/// Что помощник помнит на этом телефоне: знакомство показано и какой режим
/// выбран.
abstract interface class AssistantIntroRepository {
  Future<bool> isSeen();

  Future<void> markSeen();

  /// «Турбо»: считать подробнее.
  Future<bool> isTurbo();

  Future<void> setTurbo({required bool value});
}
