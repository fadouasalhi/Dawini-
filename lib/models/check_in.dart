// models\check_in.dart

import 'dart:convert';

import 'db_format.dart';

class CheckIn {
  final String profileId;
  final DateTime date;
  final int mood; // 1–5
  final List<String> symptoms;
  final double? glucose; // mg/dL, nullable (not all patients track glucose)
  final String notes;

  const CheckIn({
    this.profileId = 'p2',
    required this.date,
    required this.mood,
    this.symptoms = const [],
    this.glucose,
    this.notes = '',
  }) : assert(mood >= 1 && mood <= 5, 'mood must be between 1 and 5');

  // "day" is stored too, so the table can keep one check-in per profile per day.
  Map<String, Object?> toMap() => {
    'profile_id': profileId,
    'day': dayToText(date),
    'date': date.toIso8601String(),
    'mood': mood,
    'symptoms': jsonEncode(symptoms),
    'glucose': glucose,
    'notes': notes,
  };

  factory CheckIn.fromMap(Map<String, Object?> map) => CheckIn(
    profileId: map['profile_id'] as String,
    date: DateTime.parse(map['date'] as String),
    mood: map['mood'] as int,
    symptoms: (jsonDecode(map['symptoms'] as String) as List)
        .map((s) => s as String)
        .toList(),
    glucose: (map['glucose'] as num?)?.toDouble(),
    notes: (map['notes'] as String?) ?? '',
  );

  // Same profile and same calendar day.
  static bool sameDay(CheckIn a, CheckIn b) =>
      a.profileId == b.profileId &&
      a.date.year == b.date.year &&
      a.date.month == b.date.month &&
      a.date.day == b.date.day;

  CheckIn copyWith({
    String? profileId,
    DateTime? date,
    int? mood,
    List<String>? symptoms,
    double? glucose,
    String? notes,
  }) {
    return CheckIn(
      profileId: profileId ?? this.profileId,
      date: date ?? this.date,
      mood: mood ?? this.mood,
      symptoms: symptoms ?? this.symptoms,
      glucose: glucose ?? this.glucose,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() =>
      'CheckIn(${date.toIso8601String().substring(0, 10)}, mood=$mood)';
}
