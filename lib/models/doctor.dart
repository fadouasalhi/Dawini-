// lib/models/doctor.dart
// ─────────────────────────────────────────────────────────────────────────────
// Doctor model – represents a simulated verified doctor for teleconsultation.
// ─────────────────────────────────────────────────────────────────────────────

/// A doctor profile available for simulated teleconsultation.
class Doctor {
  final String id;
  final String name;
  final String specialty;
  final int yearsExperience;
  final List<String> languages;
  final String bio;
  final String photoAsset;
  final double rating;
  final double consultationPrice; // in DZD
  final String licenseNumber;
  final bool isVerified;
  final bool isAvailable;

  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.yearsExperience,
    required this.languages,
    required this.bio,
    required this.photoAsset,
    required this.rating,
    required this.consultationPrice,
    required this.licenseNumber,
    required this.isVerified,
    required this.isAvailable,
  });

  Doctor copyWith({
    String? id,
    String? name,
    String? specialty,
    int? yearsExperience,
    List<String>? languages,
    String? bio,
    String? photoAsset,
    double? rating,
    double? consultationPrice,
    String? licenseNumber,
    bool? isVerified,
    bool? isAvailable,
  }) {
    return Doctor(
      id: id ?? this.id,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      yearsExperience: yearsExperience ?? this.yearsExperience,
      languages: languages ?? this.languages,
      bio: bio ?? this.bio,
      photoAsset: photoAsset ?? this.photoAsset,
      rating: rating ?? this.rating,
      consultationPrice: consultationPrice ?? this.consultationPrice,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      isVerified: isVerified ?? this.isVerified,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
