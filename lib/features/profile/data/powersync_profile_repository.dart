import 'dart:convert';

import 'package:ordo/core/result/result.dart';
import 'package:ordo/features/profile/domain/profile.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Профиль в локальной базе. Прямо в таблицу `profiles` не пишем: сервер
/// должен обновить и снимки имени в чатах, поэтому уходит документ.
final class PowerSyncProfileRepository implements ProfileRepository {
  new({required this._db, required this._currentUserId, required this._rpc});

  final PowerSyncDatabase _db;
  final String? Function() _currentUserId;

  /// Вызов серверной функции; в тестах подменяется.
  final Future<Object?> Function(String function, Map<String, Object?> params)
  _rpc;

  @override
  Stream<Profile?> watchMine() {
    final me = _currentUserId();
    if (me == null) return Stream.value(null);
    return _db
        .watch(
          'SELECT full_name, phone, avatar_path, show_to_shops, '
          'account_kind, findable_by_phone, nickname '
          'FROM profiles WHERE id = ?',
          parameters: [me],
        )
        .map(
          (rows) => rows.isEmpty
              ? Profile(id: me)
              : Profile(
                  id: me,
                  name: rows.first['full_name'] as String?,
                  phone: rows.first['phone'] as String?,
                  avatarPath: rows.first['avatar_path'] as String?,
                  showToShops: rows.first['show_to_shops'] == 1,
                  kind: AccountKind.values
                      .asNameMap()[rows.first['account_kind']],
                  // Пусто, пока строка не пришла заново: по умолчанию «да».
                  findable: rows.first['findable_by_phone'] != 0,
                  nickname: rows.first['nickname'] as String?,
                ),
        )
        .distinct();
  }

  @override
  Future<void> update({
    String? name,
    bool? showToShops,
    AccountKind? kind,
    bool? findable,
  }) async {
    final text = name?.trim();
    await _save({
      if (text != null && text.isNotEmpty) 'full_name': text,
      'show_to_shops': ?showToShops,
      'account_kind': ?kind?.name,
      'findable_by_phone': ?findable,
    });
  }

  @override
  Future<void> setAvatar(String? path) => _save({'avatar_path': path ?? ''});

  @override
  Future<Result<void, NicknameFailure>> setNickname(String nickname) async {
    if (Nickname.clean(nickname).isNotEmpty && !Nickname.isValid(nickname)) {
      return const Err(NicknameFailure(NicknameProblem.invalid));
    }
    try {
      // Новый ник вернётся обычной синхронизацией: писать его в базу самим
      // нельзя, такая строка ушла бы на сервер мимо проверки.
      await _rpc('set_my_nickname', {'p_nickname': Nickname.clean(nickname)});
      return const Ok(null);
    } on PostgrestException catch (e) {
      return Err(
        NicknameFailure(
          e.message == 'nickname_taken'
              ? NicknameProblem.taken
              : NicknameProblem.invalid,
        ),
      );
    } on Exception {
      return const Err(NicknameFailure(NicknameProblem.offline));
    }
  }

  @override
  Future<Result<List<String>, NicknameFailure>> freeNicknames(
    List<String> nicknames,
  ) async {
    if (nicknames.isEmpty) return const Ok([]);
    try {
      final rows = await _rpc('nicknames_free', {'p_nicknames': nicknames});
      return Ok([for (final nick in rows! as List) nick as String]);
    } on Exception {
      // Подсказка необязательна: без неё ник проверится при сохранении.
      return const Err(NicknameFailure(NicknameProblem.offline));
    }
  }

  Future<void> _save(Map<String, Object?> changes) async {
    final me = _currentUserId();
    if (me == null || changes.isEmpty) return;
    await _db.writeTransaction((tx) async {
      for (final MapEntry(:key, :value) in changes.entries) {
        await tx.execute('UPDATE profiles SET $key = ? WHERE id = ?', [
          switch (value) {
            '' => null,
            final bool on => on ? 1 : 0,
            _ => value,
          },
          me,
        ]);
      }
      // Своё имя и фото видны в своих чатах сразу.
      if (changes.containsKey('avatar_path')) {
        await tx.execute(
          'UPDATE chat_members SET avatar_path = ? WHERE user_id = ?',
          [
            if (changes['avatar_path'] == '') null else changes['avatar_path'],
            me,
          ],
        );
      }
      await tx.execute(
        'INSERT INTO $documentOutboxTable (id, kind, payload) '
        "VALUES (?, 'profile', ?)",
        [uuid.v4(), jsonEncode(changes)],
      );
    });
  }
}
