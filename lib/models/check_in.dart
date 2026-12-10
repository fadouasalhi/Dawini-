// models\check_in.dart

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

  String get moodEmoji {
    const emojis = ['😢', '😕', '😐', '😊', '😁'];
    return emojis[(mood - 1).clamp(0, 4)];
  }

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
