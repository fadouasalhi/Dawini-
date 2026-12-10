// In-memory copy of the demo data. Used instead of sqflite on Chrome (sqflite
// does not run in the browser) and in the unit tests. Nothing is saved.

import '../models/check_in.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';
import '../models/profile.dart';
import 'dummy_data.dart';

class MemoryStore {
  late List<Profile> profiles;
  late List<Medicine> medicines;
  late List<DoseLog> doseLogs;
  late List<CheckIn> checkIns;
  String? activeProfileId;

  MemoryStore() {
    reset();
  }

  void reset() {
    profiles = List.of(seedProfiles);
    medicines = List.of(seedMedicines);
    doseLogs = List.of(seedDoseLogs);
    checkIns = List.of(seedCheckIns);
    activeProfileId = null;
  }
}
