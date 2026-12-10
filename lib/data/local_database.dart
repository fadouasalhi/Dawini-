import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../data/dummy_data.dart';
import '../models/check_in.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';
import '../models/profile.dart';

class StoredAppData {
  const StoredAppData({
    required this.profiles,
    required this.medicines,
    required this.doseLogs,
    required this.checkIns,
    required this.settings,
  });

  final List<Profile> profiles;
  final List<Medicine> medicines;
  final List<DoseLog> doseLogs;
  final List<CheckIn> checkIns;
  final Map<String, String> settings;
}

abstract interface class AppLocalRepository {
  Future<StoredAppData> load();
  Future<void> save(StoredAppData data);
  Future<void> close();
}

class LocalStorageException implements Exception {
  const LocalStorageException(this.message, [this.cause]);

  final String message;
  final Object? cause;

  @override
  String toString() => 'LocalStorageException: $message';
}

class LocalDatabase implements AppLocalRepository {
  Database? _database;

  @override
  Future<StoredAppData> load() async {
    try {
      final db = await _open();
      final profileRows = await db.query('profiles');
      if (profileRows.isEmpty) {
        await _seed(db);
      }

      final profiles = (await db.query('profiles'))
          .map(_profileFromRow)
          .toList(growable: false);
      final medicines = (await db.query('medicines'))
          .map(_medicineFromRow)
          .toList(growable: false);
      final doseLogs = (await db.query('dose_logs'))
          .map(_doseLogFromRow)
          .toList(growable: false);
      final checkIns = (await db.query('check_ins'))
          .map(_checkInFromRow)
          .toList(growable: false);
      final settingsRows = await db.query('settings');

      return StoredAppData(
        profiles: profiles,
        medicines: medicines,
        doseLogs: doseLogs,
        checkIns: checkIns,
        settings: {
          for (final row in settingsRows)
            row['key']! as String: row['value']! as String,
        },
      );
    } on DatabaseException catch (error) {
      throw LocalStorageException('Could not read the local database.', error);
    } on FileSystemException catch (error) {
      throw LocalStorageException('Could not access local app storage.', error);
    } on FormatException catch (error) {
      throw LocalStorageException('Stored app data is invalid.', error);
    } on ArgumentError catch (error) {
      throw LocalStorageException('Stored app data is invalid.', error);
    } on TypeError catch (error) {
      throw LocalStorageException('Stored app data is invalid.', error);
    }
  }

  @override
  Future<void> save(StoredAppData data) async {
    try {
      final db = await _open();
      await db.transaction((transaction) async {
        for (final table in const [
          'dose_logs',
          'check_ins',
          'medicines',
          'profiles',
          'settings',
        ]) {
          await transaction.delete(table);
        }

        final batch = transaction.batch();
        for (final profile in data.profiles) {
          batch.insert('profiles', _profileToRow(profile));
        }
        for (final medicine in data.medicines) {
          batch.insert('medicines', _medicineToRow(medicine));
        }
        for (final log in data.doseLogs) {
          batch.insert('dose_logs', _doseLogToRow(log));
        }
        for (final checkIn in data.checkIns) {
          batch.insert('check_ins', _checkInToRow(checkIn));
        }
        for (final entry in data.settings.entries) {
          batch.insert('settings', {'key': entry.key, 'value': entry.value});
        }
        await batch.commit(noResult: true);
      });
    } on DatabaseException catch (error) {
      throw LocalStorageException('Could not save app data locally.', error);
    } on FileSystemException catch (error) {
      throw LocalStorageException('Could not access local app storage.', error);
    }
  }

  @override
  Future<void> close() async {
    final db = _database;
    _database = null;
    await db?.close();
  }

  Future<Database> _open() async {
    final existing = _database;
    if (existing != null) return existing;

    final db = await openDatabase(
      path.join(await getDatabasesPath(), 'dawini.db'),
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE profiles (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            relationship TEXT NOT NULL,
            photo_asset TEXT NOT NULL,
            has_consent INTEGER NOT NULL
          )
        ''');
        await database.execute('''
          CREATE TABLE medicines (
            id TEXT PRIMARY KEY,
            profile_id TEXT NOT NULL,
            name TEXT NOT NULL,
            dose TEXT NOT NULL,
            pills_per_dose INTEGER NOT NULL,
            times_json TEXT NOT NULL,
            weekdays_json TEXT NOT NULL,
            pharmacist_note TEXT NOT NULL,
            expiry_date TEXT NOT NULL,
            pills_left INTEGER NOT NULL,
            photo_asset TEXT,
            photo_bytes BLOB
          )
        ''');
        await database.execute('''
          CREATE TABLE dose_logs (
            medicine_id TEXT NOT NULL,
            scheduled_hour INTEGER NOT NULL,
            scheduled_minute INTEGER NOT NULL,
            status TEXT NOT NULL,
            date TEXT NOT NULL,
            PRIMARY KEY (medicine_id, scheduled_hour, scheduled_minute, date)
          )
        ''');
        await database.execute('''
          CREATE TABLE check_ins (
            profile_id TEXT NOT NULL,
            date TEXT NOT NULL,
            mood INTEGER NOT NULL,
            symptoms_json TEXT NOT NULL,
            glucose REAL,
            notes TEXT NOT NULL,
            PRIMARY KEY (profile_id, date)
          )
        ''');
        await database.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
      },
    );
    _database = db;
    return db;
  }

  Future<void> _seed(Database db) async {
    await db.transaction((transaction) async {
      final batch = transaction.batch();
      for (final profile in seedProfiles) {
        batch.insert('profiles', _profileToRow(profile));
      }
      for (final medicine in seedMedicines) {
        batch.insert('medicines', _medicineToRow(medicine));
      }
      for (final log in seedDoseLogs) {
        batch.insert('dose_logs', _doseLogToRow(log));
      }
      for (final checkIn in seedCheckIns) {
        batch.insert('check_ins', _checkInToRow(checkIn));
      }
      batch.insert('settings', {'key': 'active_profile_id', 'value': 'p2'});
      batch.insert('settings', {'key': 'locale', 'value': 'en'});
      batch.insert('settings', {'key': 'text_size', 'value': 'standard'});
      await batch.commit(noResult: true);
    });
  }

  Map<String, Object?> _profileToRow(Profile profile) => {
        'id': profile.id,
        'name': profile.name,
        'relationship': profile.relationship.name,
        'photo_asset': profile.photoAsset,
        'has_consent': profile.hasConsent ? 1 : 0,
      };

  Profile _profileFromRow(Map<String, Object?> row) => Profile(
        id: row['id']! as String,
        name: row['name']! as String,
        relationship: Relationship.values.byName(row['relationship']! as String),
        photoAsset: row['photo_asset']! as String,
        hasConsent: row['has_consent'] == 1,
      );

  Map<String, Object?> _medicineToRow(Medicine medicine) => {
        'id': medicine.id,
        'profile_id': medicine.profileId,
        'name': medicine.name,
        'dose': medicine.dose,
        'pills_per_dose': medicine.pillsPerDose,
        'times_json': jsonEncode([
          for (final time in medicine.times)
            {'hour': time.hour, 'minute': time.minute},
        ]),
        'weekdays_json': jsonEncode(medicine.weekdays),
        'pharmacist_note': medicine.pharmacistNote,
        'expiry_date': medicine.expiryDate.toIso8601String(),
        'pills_left': medicine.pillsLeft,
        'photo_asset': medicine.photoAsset,
        'photo_bytes': medicine.photoBytes,
      };

  Medicine _medicineFromRow(Map<String, Object?> row) {
    final times = (jsonDecode(row['times_json']! as String) as List<dynamic>)
        .map((entry) {
      final time = entry as Map<String, dynamic>;
      return TimeOfDay(
        hour: time['hour']! as int,
        minute: time['minute']! as int,
      );
    }).toList(growable: false);
    final weekdays = (jsonDecode(row['weekdays_json']! as String) as List<dynamic>)
        .map((day) => day as bool)
        .toList(growable: false);
    final photoBytes = row['photo_bytes'];

    return Medicine(
      id: row['id']! as String,
      profileId: row['profile_id']! as String,
      name: row['name']! as String,
      dose: row['dose']! as String,
      pillsPerDose: row['pills_per_dose']! as int,
      times: times,
      weekdays: weekdays,
      pharmacistNote: row['pharmacist_note']! as String,
      expiryDate: DateTime.parse(row['expiry_date']! as String),
      pillsLeft: row['pills_left']! as int,
      photoAsset: row['photo_asset'] as String?,
      photoBytes: photoBytes == null ? null : Uint8List.fromList(photoBytes as List<int>),
    );
  }

  Map<String, Object?> _doseLogToRow(DoseLog log) => {
        'medicine_id': log.medicineId,
        'scheduled_hour': log.scheduledTime.hour,
        'scheduled_minute': log.scheduledTime.minute,
        'status': log.status.name,
        'date': _dateOnly(log.date),
      };

  DoseLog _doseLogFromRow(Map<String, Object?> row) => DoseLog(
        medicineId: row['medicine_id']! as String,
        scheduledTime: TimeOfDay(
          hour: row['scheduled_hour']! as int,
          minute: row['scheduled_minute']! as int,
        ),
        status: DoseStatus.values.byName(row['status']! as String),
        date: DateTime.parse(row['date']! as String),
      );

  Map<String, Object?> _checkInToRow(CheckIn checkIn) => {
        'profile_id': checkIn.profileId,
        'date': _dateOnly(checkIn.date),
        'mood': checkIn.mood,
        'symptoms_json': jsonEncode(checkIn.symptoms),
        'glucose': checkIn.glucose,
        'notes': checkIn.notes,
      };

  CheckIn _checkInFromRow(Map<String, Object?> row) => CheckIn(
        profileId: row['profile_id']! as String,
        date: DateTime.parse(row['date']! as String),
        mood: row['mood']! as int,
        symptoms: (jsonDecode(row['symptoms_json']! as String) as List<dynamic>)
            .map((symptom) => symptom as String)
            .toList(growable: false),
        glucose: (row['glucose'] as num?)?.toDouble(),
        notes: row['notes']! as String,
      );

  String _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day).toIso8601String();
}
