// Medicines and dose logs for every profile. The sqflite version also keeps
// medicine photos as files in the app documents folder (only the path goes
// in the database).

import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../data/memory_store.dart';
import '../database/app_database.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';

abstract class MedicineRepository {
  Future<List<Medicine>> fetchMedicines();
  Future<List<DoseLog>> fetchDoseLogs();

  // Both return the medicine as it was saved (photo moved to a file).
  Future<Medicine> addMedicine(Medicine medicine, List<DoseLog> todayLogs);
  Future<Medicine> updateMedicine(Medicine medicine);

  // Deleting a medicine also deletes its dose history.
  Future<void> deleteMedicine(String medicineId);

  // Insert or replace the logs for these medicine/day/time slots.
  Future<void> saveDoseLogs(List<DoseLog> logs);
}

class SqliteMedicineRepository implements MedicineRepository {
  final AppDatabase _db;

  SqliteMedicineRepository(this._db);

  @override
  Future<List<Medicine>> fetchMedicines() async {
    final db = await _db.database;
    final rows = await db.query('medicines', orderBy: 'rowid');
    return rows.map(Medicine.fromMap).toList();
  }

  @override
  Future<List<DoseLog>> fetchDoseLogs() async {
    final db = await _db.database;
    final rows = await db.query('dose_logs', orderBy: 'id');
    return rows.map(DoseLog.fromMap).toList();
  }

  @override
  Future<Medicine> addMedicine(
    Medicine medicine,
    List<DoseLog> todayLogs,
  ) async {
    final saved = await _storePhoto(medicine, oldPath: null);
    final db = await _db.database;
    await db.transaction((txn) async {
      await txn.insert('medicines', saved.toMap());
      for (final log in todayLogs) {
        await txn.insert(
          'dose_logs',
          log.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
    return saved;
  }

  @override
  Future<Medicine> updateMedicine(Medicine medicine) async {
    final db = await _db.database;
    final oldPath = await _photoPathOf(db, medicine.id);
    final saved = await _storePhoto(medicine, oldPath: oldPath);
    await db.update(
      'medicines',
      saved.toMap(),
      where: 'id = ?',
      whereArgs: [medicine.id],
    );
    return saved;
  }

  @override
  Future<void> deleteMedicine(String medicineId) async {
    final db = await _db.database;
    final oldPath = await _photoPathOf(db, medicineId);
    // dose_logs rows go too (ON DELETE CASCADE).
    await db.delete('medicines', where: 'id = ?', whereArgs: [medicineId]);
    await _deleteFile(oldPath);
  }

  @override
  Future<void> saveDoseLogs(List<DoseLog> logs) async {
    if (logs.isEmpty) return;
    final db = await _db.database;
    final batch = db.batch();
    for (final log in logs) {
      batch.insert(
        'dose_logs',
        log.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<String?> _photoPathOf(Database db, String medicineId) async {
    final rows = await db.query(
      'medicines',
      columns: ['photo_path'],
      where: 'id = ?',
      whereArgs: [medicineId],
    );
    return rows.isEmpty ? null : rows.first['photo_path'] as String?;
  }

  // New photo picked: write it to a file and keep only the path.
  // Photo removed: delete the old file.
  Future<Medicine> _storePhoto(Medicine m, {required String? oldPath}) async {
    final bytes = m.photoBytes;
    if (bytes != null) {
      final dir = await photosDirectory();
      // The time in the name makes sure Flutter does not show a cached old image.
      final file = File(
        join(dir.path, '${m.id}_${DateTime.now().millisecondsSinceEpoch}.jpg'),
      );
      await file.writeAsBytes(bytes, flush: true);
      if (oldPath != file.path) await _deleteFile(oldPath);
      return m.copyWith(photoPath: file.path, clearPhotoBytes: true);
    }
    if (m.photoPath == null) await _deleteFile(oldPath);
    return m;
  }

  static Future<Directory> photosDirectory() async {
    // On the phone this is the app's private documents folder. On desktop we
    // use the app support folder so photos do not land in the user's Documents.
    final docs = Platform.isAndroid || Platform.isIOS
        ? await getApplicationDocumentsDirectory()
        : await getApplicationSupportDirectory();
    final dir = Directory(join(docs.path, 'medicine_photos'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<void> _deleteFile(String? path) async {
    if (path == null) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }
}

class MemoryMedicineRepository implements MedicineRepository {
  final MemoryStore _store;

  MemoryMedicineRepository(this._store);

  @override
  Future<List<Medicine>> fetchMedicines() async => List.of(_store.medicines);

  @override
  Future<List<DoseLog>> fetchDoseLogs() async => List.of(_store.doseLogs);

  // Photos stay as bytes in memory here.
  @override
  Future<Medicine> addMedicine(
    Medicine medicine,
    List<DoseLog> todayLogs,
  ) async {
    _store.medicines.add(medicine);
    _store.doseLogs.addAll(todayLogs);
    return medicine;
  }

  @override
  Future<Medicine> updateMedicine(Medicine medicine) async {
    final i = _store.medicines.indexWhere((m) => m.id == medicine.id);
    if (i != -1) _store.medicines[i] = medicine;
    return medicine;
  }

  @override
  Future<void> deleteMedicine(String medicineId) async {
    _store.medicines.removeWhere((m) => m.id == medicineId);
    _store.doseLogs.removeWhere((l) => l.medicineId == medicineId);
  }

  @override
  Future<void> saveDoseLogs(List<DoseLog> logs) async {
    for (final log in logs) {
      final i = _store.doseLogs.indexWhere(
        (l) => l.isSameSlot(log.medicineId, log.scheduledTime, log.date),
      );
      if (i == -1) {
        _store.doseLogs.add(log);
      } else {
        _store.doseLogs[i] = log;
      }
    }
  }
}
