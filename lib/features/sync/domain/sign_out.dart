import 'package:ordo/core/result/result.dart';

/// Выход из аккаунта. Локальная база стирается, поэтому выйти можно только
/// когда все изменения дошли до сервера: иначе продажа пропадёт.
abstract interface class SignOutService {
  Future<Result<void, SignOutBlocked>> signOut();
}

/// В очереди есть неотправленные изменения.
final class SignOutBlocked extends Failure {
  const new(this.pendingUploads);

  final int pendingUploads;

  @override
  String get debugMessage => 'Не отправлено изменений: $pendingUploads';
}
