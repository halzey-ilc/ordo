/// Показывали ли приветствие на этом телефоне.
abstract interface class WelcomeRepository {
  Future<bool> isSeen();

  Future<void> markSeen();
}
