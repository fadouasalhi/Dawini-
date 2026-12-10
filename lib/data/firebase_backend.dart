import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'local_database.dart';

class FirebaseBackend {
  FirebaseBackend({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _authOverride = auth,
        _firestoreOverride = firestore;

  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  String get userId {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'not-authenticated',
        message: 'Sign in anonymously before syncing Dawini data.',
      );
    }
    return uid;
  }

  Future<void> signIn() async {
    if (_auth.currentUser == null) await _auth.signInAnonymously();
  }

  Future<void> saveDeviceToken(String token) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('devices')
        .doc('current')
        .set({
      'token': token,
      'updatedAt': FieldValue.serverTimestamp(),
      'platform': 'android',
    });
  }

  Future<void> sync(StoredAppData data) async {
    final user = _firestore.collection('users').doc(userId);
    await _replaceCollection(
      user.collection('profiles'),
      data.profiles.map((profile) => (
            id: profile.id,
            values: {
              'name': profile.name,
              'relationship': profile.relationship.name,
              'photoAsset': profile.photoAsset,
              'hasConsent': profile.hasConsent,
            },
          )),
    );
    await _replaceCollection(
      user.collection('medicines'),
      data.medicines.map((medicine) => (
            id: medicine.id,
            values: {
              'profileId': medicine.profileId,
              'name': medicine.name,
              'dose': medicine.dose,
              'pillsPerDose': medicine.pillsPerDose,
              'times': [
                for (final time in medicine.times)
                  {'hour': time.hour, 'minute': time.minute},
              ],
              'weekdays': medicine.weekdays,
              'pharmacistNote': medicine.pharmacistNote,
              'expiryDate': Timestamp.fromDate(medicine.expiryDate),
              'pillsLeft': medicine.pillsLeft,
            },
          )),
    );
    await _replaceCollection(
      user.collection('dose_logs'),
      data.doseLogs.map((log) => (
            id: '${log.medicineId}_${_dateKey(log.date)}_'
                '${log.scheduledTime.hour}_${log.scheduledTime.minute}',
            values: {
              'medicineId': log.medicineId,
              'scheduledHour': log.scheduledTime.hour,
              'scheduledMinute': log.scheduledTime.minute,
              'status': log.status.name,
              'date': Timestamp.fromDate(log.date),
            },
          )),
    );
    await _replaceCollection(
      user.collection('check_ins'),
      data.checkIns.map((checkIn) => (
            id: '${checkIn.profileId}_${_dateKey(checkIn.date)}',
            values: {
              'profileId': checkIn.profileId,
              'date': Timestamp.fromDate(checkIn.date),
              'mood': checkIn.mood,
              'symptoms': checkIn.symptoms,
              'glucose': checkIn.glucose,
              'notes': checkIn.notes,
            },
          )),
    );
    await user.collection('settings').doc('app').set({
      'activeProfileId': data.settings['active_profile_id'],
      'locale': data.settings['locale'],
      'textSize': data.settings['text_size'],
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _replaceCollection(
    CollectionReference<Map<String, dynamic>> collection,
    Iterable<({String id, Map<String, Object?> values})> records,
  ) async {
    final values = records.toList(growable: false);
    final incomingIds = values.map((record) => record.id).toSet();
    final existing = await collection.get();
    final operations =
        <({DocumentReference<Map<String, dynamic>> ref, Map<String, dynamic>? values})>[
      for (final document in existing.docs)
        if (!incomingIds.contains(document.id))
          (ref: document.reference, values: null),
      for (final record in values)
        (ref: collection.doc(record.id), values: record.values),
    ];

    for (var start = 0; start < operations.length; start += 400) {
      final batch = _firestore.batch();
      final end = (start + 400).clamp(0, operations.length).toInt();
      for (final operation in operations.sublist(start, end)) {
        final data = operation.values;
        if (data == null) {
          batch.delete(operation.ref);
        } else {
          batch.set(operation.ref, data);
        }
      }
      await batch.commit();
    }
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
