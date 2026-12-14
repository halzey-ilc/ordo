import 'dart:async';

import 'package:logging/logging.dart';
import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/auth/auth.dart';
import 'package:ordo/features/onboarding/domain/onboarding_repository.dart';
import 'package:ordo/features/onboarding/domain/shop_draft.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

final _log = Logger('onboarding');

/// Магазин создаёт сервер (RPC `create_organization`), а состояние сессии
/// читается из локальной базы: после входа приложение работает офлайн.
final class SupabaseOnboardingRepository implements OnboardingRepository {
  const new({required this._auth, required this._db, required this._client});

  final AuthRepository _auth;
  final PowerSyncDatabase _db;
  final SupabaseClient _client;

  @override
  Stream<SessionStatus> watchStatus() {
    late StreamController<SessionStatus> controller;
    StreamSubscription<AuthUser?>? authSub;
    final inner = <StreamSubscription<Object?>>[];

    Future<void> cancelInner() async {
      for (final s in inner) {
        await s.cancel();
      }
      inner.clear();
    }

    Future<void> onUser(AuthUser? user) async {
      await cancelInner();
      if (user == null) {
        controller.add(SessionStatus.signedOut);
        return;
      }
      var hasSynced = _db.currentStatus.hasSynced ?? false;
      var hasShop = false;
      var isBuyer = false;
      void emit() => controller.add(
        hasShop
            ? SessionStatus.ready
            // Выбор уже на телефоне: ждать сеть покупателю незачем.
            : isBuyer
            ? SessionStatus.buyer
            : hasSynced
            ? SessionStatus.needsShop
            : SessionStatus.loading,
      );
      emit();
      inner
        ..add(
          _db.statusStream.listen((s) {
            hasSynced = s.hasSynced ?? false;
            emit();
          }),
        )
        ..add(
          _db
              .watch(
                // Одним запросом: иначе между двумя ответами владелец
                // магазина на миг увидел бы экран покупателя.
                'SELECT (SELECT count(*) FROM memberships '
                'WHERE user_id = ? AND is_active = 1) AS n, '
                '(SELECT account_kind FROM profiles WHERE id = ?) AS kind',
                parameters: [user.id, user.id],
              )
              .listen((rows) {
                hasShop = (rows.first['n']! as int) > 0;
                isBuyer = rows.first['kind'] == 'buyer';
                emit();
              }, onError: controller.addError),
        );
    }

    controller = StreamController<SessionStatus>(
      onListen: () {
        authSub = _auth.watchUser().listen(
          (user) => unawaited(onUser(user)),
          onError: controller.addError,
        );
      },
      onCancel: () async {
        await authSub?.cancel();
        await cancelInner();
      },
    );
    return controller.stream.distinct();
  }

  @override
  Future<Result<String, OnboardingFailure>> createShop(ShopDraft draft) async {
    try {
      final orgId = await _client.rpc<String>(
        'create_organization',
        params: {
          'p_name': draft.shopName,
          'p_niche': draft.niche.code,
          'p_location_name': draft.locationName,
          'p_location_address': draft.locationAddress,
          'p_owner_name': draft.ownerName,
        },
      );
      return Ok(orgId);
    } on PostgrestException catch (e) {
      _log.warning('Сервер не создал магазин', e);
      return Err(OnboardingUnexpected(e.message));
    } on Exception catch (e) {
      // Сеть: SocketException, ClientException, таймаут.
      _log.info('Нет связи при создании магазина', e);
      return const Err(OnboardingNetworkError());
    }
  }
}
