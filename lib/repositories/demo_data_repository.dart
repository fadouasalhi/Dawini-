// "Reset demo data" in Settings: puts the app back to the seed data,
// handy before recording a demo video.

import 'dart:io';

import '../data/memory_store.dart';
import '../database/app_database.dart';
import 'medicine_repository.dart';
import 'profile_repository.dart';

abstract class DemoDataRepository {
  Future<void> resetToSeed();
}

class SqliteDemoDataRepository implements DemoDataRepository {
  final AppDatabase _db;

  SqliteDemoDataRepository(this._db);

  @override
  Future<void> resetToSeed() async {
    await _db.resetToSeed();
    // Picked photos are not in the seed anymore, remove the files too.
    final dir = await SqliteMedicineRepository.photosDirectory();
    await for (final entry in dir.list()) {
      if (entry is File) await entry.delete();
    }
    await SqliteProfileRepository.clearActiveId();
  }
}

class MemoryDemoDataRepository implements DemoDataRepository {
  final MemoryStore _store;

  MemoryDemoDataRepository(this._store);

  @override
  Future<void> resetToSeed() async => _store.reset();
}
