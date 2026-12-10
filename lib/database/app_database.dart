// The local sqflite database. Health data (profiles, medicines, doses,
// check-ins) only lives here, on the phone.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../data/dummy_data.dart';

class AppDatabase {
  static const _fileName = 'dawini.db';
  // Raise this and add an onUpgrade step when a table changes.
  static const _version = 1;

  // Only the tests pass a path (a temporary file).
  final String? path;

  AppDatabase({this.path});

  Database? _db;
  static bool _ffiReady = false; // desktop setup is done only once

  Future<Database> get database async => _db ??= await _open();

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<Database> _open() async {
    // sqflite only has native code for Android/iOS/macOS. On Windows and Linux
    // (handy to test without an emulator) the ffi version does the same job.
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux) && !_ffiReady) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      _ffiReady = true;
    }
    final dbPath = path ?? join(await getDatabasesPath(), _fileName);
    final db = await openDatabase(
      dbPath,
      version: _version,
      // Needed so deleting a medicine also deletes its dose logs.
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createTables,
    );
    await _seedIfEmpty(db);
    return db;
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE profiles (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        relationship TEXT NOT NULL,
        photo_asset TEXT,
        has_consent INTEGER NOT NULL DEFAULT 1
      )''');
    await db.execute('''
      CREATE TABLE medicines (
        id TEXT PRIMARY KEY,
        profile_id TEXT NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
        name TEXT NOT NULL,
        dose TEXT NOT NULL,
        pills_per_dose INTEGER NOT NULL,
        times TEXT NOT NULL,
        weekdays TEXT NOT NULL,
        pharmacist_note TEXT,
        expiry_date TEXT NOT NULL,
        pills_left INTEGER NOT NULL,
        photo_asset TEXT,
        photo_path TEXT
      )''');
    await db.execute('''
      CREATE TABLE dose_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medicine_id TEXT NOT NULL REFERENCES medicines(id) ON DELETE CASCADE,
        scheduled_date TEXT NOT NULL,
        scheduled_time TEXT NOT NULL,
        status TEXT NOT NULL,
        UNIQUE (medicine_id, scheduled_date, scheduled_time)
      )''');
    await db.execute('''
      CREATE TABLE check_ins (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profile_id TEXT NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
        day TEXT NOT NULL,
        date TEXT NOT NULL,
        mood INTEGER NOT NULL,
        symptoms TEXT NOT NULL,
        glucose REAL,
        notes TEXT,
        UNIQUE (profile_id, day)
      )''');
  }

  // First launch only: fill the empty tables with the demo data.
  Future<void> _seedIfEmpty(Database db) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM profiles'),
    );
    if (count != null && count > 0) return;
    await _insertSeed(db);
  }

  Future<void> _insertSeed(Database db) async {
    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final p in seedProfiles) {
        batch.insert('profiles', p.toMap());
      }
      for (final m in seedMedicines) {
        batch.insert('medicines', m.toMap());
      }
      for (final l in seedDoseLogs) {
        batch.insert(
          'dose_logs',
          l.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      for (final c in seedCheckIns) {
        batch.insert(
          'check_ins',
          c.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  // "Reset demo data" in Settings: empty every table and put the seed back.
  Future<void> resetToSeed() async {
    final db = await database;
    await db.transaction((txn) async {
      // Children first because of the foreign keys.
      await txn.delete('dose_logs');
      await txn.delete('check_ins');
      await txn.delete('medicines');
      await txn.delete('profiles');
    });
    await _insertSeed(db);
  }
}
