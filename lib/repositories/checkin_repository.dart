// Daily check-ins (mood, symptoms, glucose) for every profile.

import 'package:sqflite/sqflite.dart';

import '../data/memory_store.dart';
import '../database/app_database.dart';
import '../models/check_in.dart';

abstract class CheckInRepository {
  Future<List<CheckIn>> fetchCheckIns();

  // One check-in per profile per day: a new one replaces today's.
  Future<void> saveCheckIn(CheckIn checkIn);
}

class SqliteCheckInRepository implements CheckInRepository {
  final AppDatabase _db;

  SqliteCheckInRepository(this._db);

  @override
  Future<List<CheckIn>> fetchCheckIns() async {
    final db = await _db.database;
    final rows = await db.query('check_ins', orderBy: 'date DESC');
    return rows.map(CheckIn.fromMap).toList();
  }

  // The UNIQUE (profile_id, day) rule + replace does the "one per day" part.
  @override
  Future<void> saveCheckIn(CheckIn checkIn) async {
    final db = await _db.database;
    await db.insert(
      'check_ins',
      checkIn.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

class MemoryCheckInRepository implements CheckInRepository {
  final MemoryStore _store;

  MemoryCheckInRepository(this._store);

  @override
  Future<List<CheckIn>> fetchCheckIns() async => List.of(_store.checkIns);

  @override
  Future<void> saveCheckIn(CheckIn checkIn) async {
    _store.checkIns.removeWhere((c) => CheckIn.sameDay(c, checkIn));
    _store.checkIns.add(checkIn);
  }
}
