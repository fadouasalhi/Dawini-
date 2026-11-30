// Medicine prescription and schedule model.

import 'dart:typed_data';
import 'package:flutter/material.dart';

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
  final Uint8List? photoBytes;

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
  }) : assert(weekdays.length == 7, 'weekdays must have exactly 7 elements');

  bool expiresWithin(int days) {
    final cutoff = DateTime.now().add(Duration(days: days));
    return expiryDate.isBefore(cutoff);
  }

  int get daysUntilExpiry =>
      expiryDate.difference(DateTime.now()).inDays;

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
    );
  }

  @override
  String toString() => 'Medicine($id, $name, $dose)';
}
