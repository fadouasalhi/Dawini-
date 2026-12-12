// Runs the real sqflite repositories on the PC (sqflite_common_ffi) with a
// temporary database file, to check that data is still there after reopening.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dawini/data/dummy_data.dart';
import 'package:dawini/database/app_database.dart';
import 'package:dawini/models/check_in.dart';
import 'package:dawini/models/dose_log.dart';
import 'package:dawini/models/medicine.dart';
import 'package:dawini/repositories/checkin_repository.dart';
import 'package:dawini/repositories/medicine_repository.dart';
import 'package:dawini/repositories/profile_repository.dart';

void main() {
  late Directory tempDir;
  late String dbPath;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('dawini_test');
    dbPath = '${tempDir.path}${Platform.pathSeparator}dawini.db';
  });

  tearDown(() async {
    await tempDir.delete(recursive: true);
  });

  test('first open seeds the demo data', () async {
    final db = AppDatabase(path: dbPath);
    expect(
      (await SqliteProfileRepository(db).fetchProfiles()).length,
      seedProfiles.length,
    );
    expect(
      (await SqliteMedicineRepository(db).fetchMedicines()).length,
      seedMedicines.length,
    );
    expect(
      (await SqliteCheckInRepository(db).fetchCheckIns()).length,
      seedCheckIns.length,
    );
    await db.close();
  });

  test('changes are still there after reopening the database', () async {
    final db = AppDatabase(path: dbPath);
    final meds = SqliteMedicineRepository(db);
    final today = DateTime(2026, 12, 10);
    const nine = TimeOfDay(hour: 9, minute: 0);

    final med = Medicine(
      id: 'm_new',
      profileId: 'p1',
      name: 'Ibuprofen',
      dose: '200 mg',
      pillsPerDose: 1,
      times: const [nine],
      weekdays: const [true, false, true, false, true, false, true],
      expiryDate: DateTime(2027, 5, 1),
      pillsLeft: 12,
    );
    await meds.addMedicine(med, [
      DoseLog(
        medicineId: 'm_new',
        scheduledTime: nine,
        status: DoseStatus.pending,
        date: today,
      ),
    ]);
    await meds.saveDoseLogs([
      DoseLog(
        medicineId: 'm_new',
        scheduledTime: nine,
        status: DoseStatus.taken,
        date: today,
      ),
    ]);
    await meds.updateMedicine(med.copyWith(pillsLeft: 11));
    await SqliteCheckInRepository(db).saveCheckIn(
      CheckIn(profileId: 'p1', date: DateTime(2026, 12, 10, 18), mood: 4),
    );
    await db.close();

    // "Close and reopen the app"
    final reopened = AppDatabase(path: dbPath);
    final saved = (await SqliteMedicineRepository(
      reopened,
    ).fetchMedicines()).firstWhere((m) => m.id == 'm_new');
    expect(saved.pillsLeft, 11);
    expect(saved.weekdays, med.weekdays);
    final logs = (await SqliteMedicineRepository(
      reopened,
    ).fetchDoseLogs()).where((l) => l.medicineId == 'm_new').toList();
    expect(logs.length, 1); // replaced, not duplicated
    expect(logs.single.status, DoseStatus.taken);
    expect(
      (await SqliteCheckInRepository(
        reopened,
      ).fetchCheckIns()).any((c) => c.profileId == 'p1' && c.mood == 4),
      true,
    );
    // seed was not inserted a second time
    expect(
      (await SqliteProfileRepository(reopened).fetchProfiles()).length,
      seedProfiles.length,
    );

    // deleting the medicine removes its dose logs too (foreign key cascade)
    await SqliteMedicineRepository(reopened).deleteMedicine('m_new');
    expect(
      (await SqliteMedicineRepository(
        reopened,
      ).fetchDoseLogs()).any((l) => l.medicineId == 'm_new'),
      false,
    );

    // deleting a profile removes its medicines and check-ins too
    await SqliteProfileRepository(reopened).deleteProfile('p2');
    expect(
      (await SqliteMedicineRepository(
        reopened,
      ).fetchMedicines()).any((m) => m.profileId == 'p2'),
      false,
    );
    expect(
      (await SqliteCheckInRepository(
        reopened,
      ).fetchCheckIns()).any((c) => c.profileId == 'p2'),
      false,
    );

    await reopened.resetToSeed();
    expect(
      (await SqliteMedicineRepository(reopened).fetchMedicines()).length,
      seedMedicines.length,
    );
    await reopened.close();
  });
}
