import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:artesanias_andinas/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('FavoritesDao - integración con BD en memoria', () {
    test('G5-T1: addFavorite persiste en BD', () async {
      await db.favoritesDao.addFavorite(productId: 1, userId: 'usr-test');
      final favorites = await db.favoritesDao.getFavoritesByUser('usr-test');
      expect(favorites, hasLength(1));
    });

    test('G5-T2: isFavorite true después de addFavorite', () async {
      await db.favoritesDao.addFavorite(productId: 2, userId: 'usr-test');
      final result = await db.favoritesDao.isFavorite(productId: 2, userId: 'usr-test');
      expect(result, isTrue);
    });

    test('G5-T3: isFavorite false para producto no guardado', () async {
      final result = await db.favoritesDao.isFavorite(productId: 99, userId: 'usr-test');
      expect(result, isFalse);
    });
  });

  group('SyncQueueDao - cola de sincronización offline', () {
    test('G5-T4: enqueue guarda operación con estado pending', () async {
      await db.syncQueueDao.enqueue(
        operation: 'INSERT',
        entityType: 'favorite',
        entityId: 1,
        payload: '{"productId":1}',
      );
      final pending = await db.syncQueueDao.getPending();
      expect(pending, hasLength(1));
      expect(pending.first.synced, false);
    });

    test('G5-T5: markDone cambia estado a done', () async {
      await db.syncQueueDao.enqueue(
        operation: 'DELETE',
        entityType: 'favorite',
        entityId: 1,
      );
      final pending = await db.syncQueueDao.getPending();
      await db.syncQueueDao.markDone(pending.first.id);
      final stillPending = await db.syncQueueDao.getPending();
      expect(stillPending, isEmpty);
    });
  });
}