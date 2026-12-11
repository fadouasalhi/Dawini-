// Medicine prescription and schedule model.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'db_format.dart';

class Medicine {
  final String id;
  final String profileId;
  final String name;
  final String dose;
  final int pillsPerDose;
  final List<TimeOfDay> times;
  final List<bool> weekdays; // length 7, index 0 = Monday
  final String pharmacistNote;
  final DateTime expiryDate;
  final int pillsLeft;
  final String? photoAsset;
  // Picked photo before it is saved (preview). After saving, only photoPath
  // is kept: the image is a file in the app documents folder.
  final Uint8List? photoBytes;
  final String? photoPath;

  const Medicine({
    required this.id,
    required this.profileId,
    required this.name,
    required this.dose,
    required this.pillsPerDose,
    required this.times,
    required this.weekdays,
    this.pharmacistNote = '',
    required this.expiryDate,
    required this.pillsLeft,
    this.photoAsset,
    this.photoBytes,
    this.photoPath,
  }) : assert(weekdays.length == 7, 'weekdays must have exactly 7 elements');

  bool expiresWithin(int days) {
    final cutoff = DateTime.now().add(Duration(days: days));
    return expiryDate.isBefore(cutoff);
  }

  int get daysUntilExpiry => expiryDate.difference(DateTime.now()).inDays;

  Medicine copyWith({
    String? id,
    String? profileId,
    String? name,
    String? dose,
    int? pillsPerDose,
    List<TimeOfDay>? times,
    List<bool>? weekdays,
    String? pharmacistNote,
    DateTime? expiryDate,
    int? pillsLeft,
    String? photoAsset,
    Uint8List? photoBytes,
    bool clearPhotoBytes = false,
    String? photoPath,
    bool clearPhotoPath = false,
  }) {
    return Medicine(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      name: name ?? this.name,
      dose: dose ?? this.dose,
      pillsPerDose: pillsPerDose ?? this.pillsPerDose,
      times: times ?? this.times,
      weekdays: weekdays ?? this.weekdays,
      pharmacistNote: pharmacistNote ?? this.pharmacistNote,
      expiryDate: expiryDate ?? this.expiryDate,
      pillsLeft: pillsLeft ?? this.pillsLeft,
      photoAsset: photoAsset ?? this.photoAsset,
      photoBytes: clearPhotoBytes ? null : (photoBytes ?? this.photoBytes),
      photoPath: clearPhotoPath ? null : (photoPath ?? this.photoPath),
    );
  }

  // times and weekdays are lists, they are saved as JSON text.
  Map<String, Object?> toMap() => {
    'id': id,
    'profile_id': profileId,
    'name': name,
    'dose': dose,
    'pills_per_dose': pillsPerDose,
    'times': jsonEncode(times.map(timeToText).toList()),
    'weekdays': jsonEncode(weekdays),
    'pharmacist_note': pharmacistNote,
    'expiry_date': expiryDate.toIso8601String(),
    'pills_left': pillsLeft,
    'photo_asset': photoAsset,
    'photo_path': photoPath,
  };

  factory Medicine.fromMap(Map<String, Object?> map) => Medicine(
    id: map['id'] as String,
    profileId: map['profile_id'] as String,
    name: map['name'] as String,
    dose: map['dose'] as String,
    pillsPerDose: map['pills_per_dose'] as int,
    times: (jsonDecode(map['times'] as String) as List)
        .map((t) => timeFromText(t as String))
        .toList(),
    weekdays: (jsonDecode(map['weekdays'] as String) as List)
        .map((w) => w as bool)
        .toList(),
    pharmacistNote: (map['pharmacist_note'] as String?) ?? '',
    expiryDate: DateTime.parse(map['expiry_date'] as String),
    pillsLeft: map['pills_left'] as int,
    photoAsset: map['photo_asset'] as String?,
    photoPath: map['photo_path'] as String?,
  );

  @override
  String toString() => 'Medicine($id, $name, $dose)';
}
