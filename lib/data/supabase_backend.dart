import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/check_in.dart';
import '../models/dose_log.dart';
import '../models/medicine.dart';
import '../models/profile.dart';
import 'local_database.dart';

abstract interface class SupabaseBackend {
  Future<void> connect();
  Future<String> get userId;

  Future<List<Profile>> readProfiles();
  Future<void> createProfile(Profile profile);
  Future<void> updateProfile(Profile profile);
  Future<void> deleteProfile(String id);

  Future<List<Medicine>> readMedicines();
  Future<void> createMedicine(Medicine medicine);
  Future<void> updateMedicine(Medicine medicine);
  Future<void> deleteMedicine(String id);

  Future<List<DoseLog>> readDoseLogs();
  Future<void> createDoseLog(DoseLog log);
  Future<void> updateDoseLog(DoseLog log);
  Future<void> deleteDoseLog(String id);

  Future<List<CheckIn>> readCheckIns();
  Future<void> createCheckIn(CheckIn checkIn);
  Future<void> updateCheckIn(CheckIn checkIn);
  Future<void> deleteCheckIn(String id);

  Future<void> syncAppData(StoredAppData data);
  Future<bool> testConnectivity();
}

class SupabaseRepository implements SupabaseBackend {
  SupabaseRepository({SupabaseClient? client})
      : _client = client;

  final SupabaseClient? _client;

  SupabaseClient get _supabase =>
      _client ?? Supabase.instance.client;

  @override
  Future<void> connect() async {
    final current = _supabase.auth.currentSession;
    if (current == null) {
      await _supabase.auth.signInAnonymously();
    }
  }

  @override
  Future<String> get userId async {
    await connect();
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const SupabaseBackendException(
        'Supabase authentication did not provide a user.',
      );
    }
    return user.id;
  }

  @override
  Future<bool> testConnectivity() async {
    await connect();
    await _supabase
        .from('dawini_profiles')
        .select('id')
        .limit(1);
    return true;
  }

  @override
  Future<List<Profile>> readProfiles() async {
    final uid = await userId;
    final rows = await _supabase
        .from('dawini_profiles')
        .select()
        .eq('user_id', uid)
        .order('name');
    return rows.map(_profileFromRow).toList(growable: false);
  }

  @override
  Future<void> createProfile(Profile profile) async {
    await _upsertProfile(profile);
  }

  @override
  Future<void> updateProfile(Profile profile) async {
    await _upsertProfile(profile);
  }

  Future<void> _upsertProfile(Profile profile) async {
    final uid = await userId;
    await _supabase.from('dawini_profiles').upsert({
      'user_id': uid,
      'id': profile.id,
      'name': profile.name,
      'relationship': profile.relationship.name,
      'photo_asset': profile.photoAsset,
      'has_consent': profile.hasConsent,
    }, onConflict: 'user_id,id');
  }

  @override
  Future<void> deleteProfile(String id) async {
    final uid = await userId;
    await _supabase
        .from('dawini_profiles')
        .delete()
        .eq('user_id', uid)
        .eq('id', id);
  }

  @override
  Future<List<Medicine>> readMedicines() async {
    final uid = await userId;
    final rows = await _supabase
        .from('dawini_medicines')
        .select()
        .eq('user_id', uid)
        .order('name');
    return rows.map(_medicineFromRow).toList(growable: false);
  }

  @override
  Future<void> createMedicine(Medicine medicine) async {
    await _upsertMedicine(medicine);
  }

  @override
  Future<void> updateMedicine(Medicine medicine) async {
    await _upsertMedicine(medicine);
  }

  Future<void> _upsertMedicine(Medicine medicine) async {
    final uid = await userId;
    await _supabase.from('dawini_medicines').upsert({
      'user_id': uid,
      'id': medicine.id,
      'profile_id': medicine.profileId,
      'name': medicine.name,
      'dose': medicine.dose,
      'pills_per_dose': medicine.pillsPerDose,
      'times': [
        for (final time in medicine.times)
          {'hour': time.hour, 'minute': time.minute},
      ],
      'weekdays': medicine.weekdays,
      'pharmacist_note': medicine.pharmacistNote,
      'expiry_date': _dateOnly(medicine.expiryDate),
      'pills_left': medicine.pillsLeft,
      'photo_asset': medicine.photoAsset,
    }, onConflict: 'user_id,id');
  }

  @override
  Future<void> deleteMedicine(String id) async {
    final uid = await userId;
    await _supabase
        .from('dawini_medicines')
        .delete()
        .eq('user_id', uid)
        .eq('id', id);
  }

  @override
  Future<List<DoseLog>> readDoseLogs() async {
    final uid = await userId;
    final rows = await _supabase
        .from('dawini_dose_logs')
        .select()
        .eq('user_id', uid)
        .order('date', ascending: false);
    return rows.map(_doseLogFromRow).toList(growable: false);
  }

  String _doseLogId(DoseLog log) =>
      '${log.medicineId}_${_dateOnly(log.date)}_'
      '${log.scheduledTime.hour}_${log.scheduledTime.minute}';

  @override
  Future<void> createDoseLog(DoseLog log) async {
    await _upsertDoseLog(log);
  }

  @override
  Future<void> updateDoseLog(DoseLog log) async {
    await _upsertDoseLog(log);
  }

  Future<void> _upsertDoseLog(DoseLog log) async {
    final uid = await userId;
    await _supabase.from('dawini_dose_logs').upsert({
      'user_id': uid,
      'id': _doseLogId(log),
      'medicine_id': log.medicineId,
      'scheduled_hour': log.scheduledTime.hour,
      'scheduled_minute': log.scheduledTime.minute,
      'status': log.status.name,
      'date': _dateOnly(log.date),
    }, onConflict: 'user_id,id');
  }

  @override
  Future<void> deleteDoseLog(String id) async {
    final uid = await userId;
    await _supabase
        .from('dawini_dose_logs')
        .delete()
        .eq('user_id', uid)
        .eq('id', id);
  }

  @override
  Future<List<CheckIn>> readCheckIns() async {
    final uid = await userId;
    final rows = await _supabase
        .from('dawini_check_ins')
        .select()
        .eq('user_id', uid)
        .order('date', ascending: false);
    return rows.map(_checkInFromRow).toList(growable: false);
  }

  String _checkInId(CheckIn checkIn) =>
      '${checkIn.profileId}_${_dateOnly(checkIn.date)}';

  @override
  Future<void> createCheckIn(CheckIn checkIn) async {
    await _upsertCheckIn(checkIn);
  }

  @override
  Future<void> updateCheckIn(CheckIn checkIn) async {
    await _upsertCheckIn(checkIn);
  }

  Future<void> _upsertCheckIn(CheckIn checkIn) async {
    final uid = await userId;
    await _supabase.from('dawini_check_ins').upsert({
      'user_id': uid,
      'id': _checkInId(checkIn),
      'profile_id': checkIn.profileId,
      'date': _dateOnly(checkIn.date),
      'mood': checkIn.mood,
      'symptoms': checkIn.symptoms,
      'glucose': checkIn.glucose,
      'notes': checkIn.notes,
    }, onConflict: 'user_id,id');
  }

  @override
  Future<void> deleteCheckIn(String id) async {
    final uid = await userId;
    await _supabase
        .from('dawini_check_ins')
        .delete()
        .eq('user_id', uid)
        .eq('id', id);
  }

  @override
  Future<void> syncAppData(StoredAppData data) async {
    await connect();
    final uid = await userId;

    final profileIds = data.profiles.map((profile) => profile.id).toSet();
    await _replaceMissing(
      table: 'dawini_profiles',
      userId: uid,
      incomingIds: profileIds,
    );
    for (final profile in data.profiles) {
      await _upsertProfile(profile);
    }

    final medicineIds = data.medicines.map((medicine) => medicine.id).toSet();
    await _replaceMissing(
      table: 'dawini_medicines',
      userId: uid,
      incomingIds: medicineIds,
    );
    for (final medicine in data.medicines) {
      await _upsertMedicine(medicine);
    }

    final doseIds = data.doseLogs.map(_doseLogId).toSet();
    await _replaceMissing(
      table: 'dawini_dose_logs',
      userId: uid,
      incomingIds: doseIds,
    );
    for (final log in data.doseLogs) {
      await _upsertDoseLog(log);
    }

    final checkInIds = data.checkIns.map(_checkInId).toSet();
    await _replaceMissing(
      table: 'dawini_check_ins',
      userId: uid,
      incomingIds: checkInIds,
    );
    for (final checkIn in data.checkIns) {
      await _upsertCheckIn(checkIn);
    }

    await _supabase.from('dawini_settings').upsert({
      'user_id': uid,
      'active_profile_id': data.settings['active_profile_id'],
      'locale': data.settings['locale'] ?? 'en',
      'text_size': data.settings['text_size'] ?? 'standard',
    }, onConflict: 'user_id');
  }

  Future<void> _replaceMissing({
    required String table,
    required String userId,
    required Set<String> incomingIds,
  }) async {
    final rows = await _supabase
        .from(table)
        .select('id')
        .eq('user_id', userId);
    for (final row in rows) {
      final id = row['id'] as String?;
      if (id != null && !incomingIds.contains(id)) {
        await _supabase
            .from(table)
            .delete()
            .eq('user_id', userId)
            .eq('id', id);
      }
    }
  }

  Profile _profileFromRow(Map<String, dynamic> row) => Profile(
        id: row['id'] as String,
        name: row['name'] as String,
        relationship:
            Relationship.values.byName(row['relationship'] as String),
        photoAsset: row['photo_asset'] as String,
        hasConsent: row['has_consent'] as bool,
      );

  Medicine _medicineFromRow(Map<String, dynamic> row) {
    final times = (row['times'] as List<dynamic>).map((entry) {
      final value = entry as Map<String, dynamic>;
      return TimeOfDay(
        hour: value['hour'] as int,
        minute: value['minute'] as int,
      );
    }).toList(growable: false);
    final weekdays = (row['weekdays'] as List<dynamic>)
        .map((day) => day as bool)
        .toList(growable: false);
    return Medicine(
      id: row['id'] as String,
      profileId: row['profile_id'] as String,
      name: row['name'] as String,
      dose: row['dose'] as String,
      pillsPerDose: row['pills_per_dose'] as int,
      times: times,
      weekdays: weekdays,
      pharmacistNote: row['pharmacist_note'] as String? ?? '',
      expiryDate: DateTime.parse(row['expiry_date'] as String),
      pillsLeft: row['pills_left'] as int,
      photoAsset: row['photo_asset'] as String?,
    );
  }

  DoseLog _doseLogFromRow(Map<String, dynamic> row) => DoseLog(
        medicineId: row['medicine_id'] as String,
        scheduledTime: TimeOfDay(
          hour: row['scheduled_hour'] as int,
          minute: row['scheduled_minute'] as int,
        ),
        status: DoseStatus.values.byName(row['status'] as String),
        date: DateTime.parse(row['date'] as String),
      );

  CheckIn _checkInFromRow(Map<String, dynamic> row) => CheckIn(
        profileId: row['profile_id'] as String,
        date: DateTime.parse(row['date'] as String),
        mood: row['mood'] as int,
        symptoms: (row['symptoms'] as List<dynamic>)
            .map((symptom) => symptom as String)
            .toList(growable: false),
        glucose: (row['glucose'] as num?)?.toDouble(),
        notes: row['notes'] as String? ?? '',
      );

  String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

class SupabaseBackendException implements Exception {
  const SupabaseBackendException(this.message);

  final String message;

  @override
  String toString() => 'SupabaseBackendException: $message';
}
