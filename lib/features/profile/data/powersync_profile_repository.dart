import 'dart:convert';

import 'package:ordo/features/profile/domain/profile.dart';
import 'package:ordo/features/sync/sync.dart';
import 'package:powersync/powersync.dart';

/// Профиль в локальной базе. Прямо в таблицу `profiles` не пишем: сервер
/// должен обновить и снимки имени в чатах, поэтому уходит документ.
final class PowerSyncProfileRepository implements ProfileRepository {
  new({required this._db, required this._currentUserId});

  final PowerSyncDatabase _db;
  final String? Function() _currentUserId;

  @override
  Stream<Profile?> watchMine() {
    final me = _currentUserId();
    if (me == null) return Stream.value(null);
    return _db
        .watch(
          'SELECT full_name, phone, avatar_path, show_to_shops '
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
                ),
        )
        .distinct();
  }

  @override
  Future<void> update({String? name, bool? showToShops}) async {
    final text = name?.trim();
    await _save({
      if (text != null && text.isNotEmpty) 'full_name': text,
      'show_to_shops': ?showToShops,
    });
  }

  @override
  Future<void> setAvatar(String? path) => _save({'avatar_path': path ?? ''});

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
