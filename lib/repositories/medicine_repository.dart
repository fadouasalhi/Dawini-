// Medicines and dose logs for every profile. Still the dummy data in memory,
// the sqflite version will keep the same methods.

import '../data/dummy_data.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';

class MedicineRepository {
  final List<Medicine> _medicines = List.of(seedMedicines);
  final List<DoseLog> _doseLogs = List.of(seedDoseLogs);

  Future<List<Medicine>> fetchMedicines() async => List.of(_medicines);

  Future<List<DoseLog>> fetchDoseLogs() async => List.of(_doseLogs);

  Future<void> addMedicine(Medicine medicine, List<DoseLog> todayLogs) async {
    _medicines.add(medicine);
    _doseLogs.addAll(todayLogs);
  }

  Future<void> updateMedicine(Medicine medicine) async {
    final i = _medicines.indexWhere((m) => m.id == medicine.id);
    if (i != -1) _medicines[i] = medicine;
  }

  // Deleting a medicine also deletes its dose history.
  Future<void> deleteMedicine(String medicineId) async {
    _medicines.removeWhere((m) => m.id == medicineId);
    _doseLogs.removeWhere((l) => l.medicineId == medicineId);
  }

  // Insert or replace the log for this medicine, day and time.
  Future<void> saveDoseLog(DoseLog log) async {
    final i = _doseLogs.indexWhere(
      (l) => l.isSameSlot(log.medicineId, log.scheduledTime, log.date),
    );
    if (i == -1) {
      _doseLogs.add(log);
    } else {
      _doseLogs[i] = log;
    }
  }
}
