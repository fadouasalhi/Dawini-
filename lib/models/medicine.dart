// lib/models/medicine.dart
// ─────────────────────────────────────────────────────────────────────────────
// Medicine model – one prescription / medication for a given profile.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

/// Represents a single medicine assigned to a [Profile].
///
/// [id]            – unique identifier
/// [profileId]     – foreign key → Profile.id
/// [name]          – medicine name (e.g. "Metformin")
/// [dose]          – dose as a string (e.g. "500 mg")
/// [pillsPerDose]  – number of pills to take per dose (e.g. 1)
/// [times]         – list of times-of-day when the medicine is due
/// [weekdays]      – 7-element list (Mon=0 … Sun=6); true = active on that day
/// [pharmacistNote]– optional free-text note from the pharmacist
/// [expiryDate]    – when the medicine pack expires
/// [pillsLeft]     – current stock count
/// [photoAsset]    – optional local asset path for a photo of the box / pill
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
  }) : assert(weekdays.length == 7, 'weekdays must have exactly 7 elements');

  /// True if the medicine expires within the next [days] days.
  bool expiresWithin(int days) {
    final cutoff = DateTime.now().add(Duration(days: days));
    return expiryDate.isBefore(cutoff);
  }

  /// Remaining days until expiry (may be negative if already expired).
  int get daysUntilExpiry =>
      expiryDate.difference(DateTime.now()).inDays;

  /// Creates a copy with some fields replaced.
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
    );
  }

  @override
  String toString() => 'Medicine($id, $name, $dose)';
}
