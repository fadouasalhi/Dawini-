// lib/models/check_in.dart
// ─────────────────────────────────────────────────────────────────────────────
// CheckIn model – a patient's daily health self-assessment entry.
// ─────────────────────────────────────────────────────────────────────────────

/// A single daily health check-in record.
///
/// [date]     – the calendar day this check-in covers
/// [mood]     – 1 (worst) to 5 (best) emoji mood scale
/// [symptoms] – list of reported symptom strings (free-text tags)
/// [glucose]  – optional fasting blood glucose in mg/dL
/// [notes]    – optional free-text note from the patient / caregiver
class CheckIn {
  final String profileId;
  final DateTime date;
  final int mood;         // 1–5
  final List<String> symptoms;
  final double? glucose;  // mg/dL, nullable (not all patients track glucose)
  final String notes;

  const CheckIn({
    this.profileId = 'p2',
    required this.date,
    required this.mood,
    this.symptoms = const [],
    this.glucose,
    this.notes = '',
  }) : assert(mood >= 1 && mood <= 5, 'mood must be between 1 and 5');

  /// A short emoji representing the mood level.
  String get moodEmoji {
    const emojis = ['😢', '😕', '😐', '😊', '😁'];
    return emojis[(mood - 1).clamp(0, 4)];
  }

  /// Creates a copy with some fields replaced.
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
