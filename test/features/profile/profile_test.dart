import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ordo/features/profile/data/powersync_profile_repository.dart';
import 'package:ordo/features/profile/domain/profile.dart';
import 'package:ordo/features/sync/data/schema.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late Directory dir;
  late PowerSyncDatabase db;
  late PowerSyncProfileRepository repo;
  Exception? rpcError;
  final nicknames = <Object?>[];

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('ordo_profile_');
    db = PowerSyncDatabase(schema: ordoSchema, path: '${dir.path}/test.db');
    await db.initialize();
    rpcError = null;
    nicknames.clear();
    repo = PowerSyncProfileRepository(
      db: db,
      rpc: (function, params) async {
        nicknames.add(params['p_nickname']);
        if (rpcError case final error?) throw error;
        return null;
      },
      currentUserId: () => 'u1',
    );
    await db.execute(
      "INSERT INTO profiles (id, full_name, phone) VALUES ('u1', 'А', '+996')",
    );
    await db.execute(
      'INSERT INTO chat_members (id, chat_id, user_id) '
      "VALUES ('m', 'c', 'u1')",
    );
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  Future<List<Object?>> outbox() async => [
    for (
      var tx = await db.getNextCrudTransaction();
      tx != null;
      tx = await db.getNextCrudTransaction()
    ) ...[
      for (final e in tx.crud)
        if (e.table == documentOutboxTable)
          jsonDecode(e.opData!['payload']! as String),
      if (await _done(tx)) null,
    ],
  ].nonNulls.toList();

  test('ник: чистим, проверяем и объясняем отказ', () async {
    expect((await repo.setNickname(' @Aibek_CUM ')).failureOrNull, isNull);
    expect(nicknames, ['aibek_cum']);

    Future<NicknameProblem?> problem(String nick) async =>
        (await repo.setNickname(nick)).failureOrNull?.reason;
    expect(await problem('1abc'), NicknameProblem.invalid);
    expect(await problem('абвг'), NicknameProblem.invalid);
    expect(nicknames, hasLength(1), reason: 'неверный ник не шлём');

    rpcError = const PostgrestException(message: 'nickname_taken');
    expect(await problem('bermet'), NicknameProblem.taken);
    rpcError = const SocketException('нет сети');
    expect(await problem('bermet'), NicknameProblem.offline);
  });

  test('имя, фото и согласие видны сразу и уходят документами', () async {
    await repo.update(name: '  Азамат  ', showToShops: true);
    await repo.setAvatar('u1/f.jpg');
    final mine = (await repo.watchMine().first)!;
    expect(mine.name, 'Азамат');
    expect(mine.showToShops, isTrue);
    expect(mine.avatarPath, 'u1/f.jpg');
    final member = await db.get('SELECT avatar_path FROM chat_members');
    expect(member['avatar_path'], 'u1/f.jpg');
    expect(await outbox(), [
      {'full_name': 'Азамат', 'show_to_shops': true},
      {'avatar_path': 'u1/f.jpg'},
    ]);
  });

  test('выбор «покупаю» и поиск по номеру запоминаются', () async {
    final before = (await repo.watchMine().first)!;
    expect(before.kind, isNull);
    expect(before.findable, isTrue);
    await repo.update(kind: AccountKind.buyer, findable: false);
    final after = (await repo.watchMine().first)!;
    expect(after.kind, AccountKind.buyer);
    expect(after.findable, isFalse);
    expect(await outbox(), [
      {'account_kind': 'buyer', 'findable_by_phone': false},
    ]);
  });

  test('пустое имя не стирает прежнее, фото можно убрать', () async {
    await repo.update(name: '   ');
    expect((await repo.watchMine().first)!.name, 'А');
    await repo.setAvatar('u1/f.jpg');
    await repo.setAvatar(null);
    expect((await repo.watchMine().first)!.avatarPath, isNull);
  });
}

Future<bool> _done(CrudTransaction tx) async {
  await tx.complete();
  return true;
}
