// models\doctor.dart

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
  // False until the doctor creates their account: nobody could answer.
  final bool hasAccount;

  // Can a patient start (and pay for) a consultation now?
  bool get canConsult => isAvailable && isVerified && hasAccount;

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
    this.hasAccount = true,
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
      hasAccount: hasAccount,
    );
  }

  // Row from the Supabase "doctors" table. photo_url holds an asset name for
  // the demo doctors.
  factory Doctor.fromMap(Map<String, dynamic> map) => Doctor(
    id: map['id'] as String,
    name: map['name'] as String,
    specialty: map['specialty'] as String,
    yearsExperience: (map['years_experience'] as num?)?.toInt() ?? 0,
    languages: ((map['languages'] as List?) ?? const []).cast<String>(),
    bio: (map['bio'] as String?) ?? '',
    photoAsset: (map['photo_url'] as String?) ?? 'assets/images/nadia.jpg',
    rating: (map['rating'] as num?)?.toDouble() ?? 0,
    consultationPrice: (map['price'] as num?)?.toDouble() ?? 0,
    licenseNumber: map['license_number'] as String,
    isVerified: map['is_verified'] as bool? ?? false,
    isAvailable: map['is_available'] as bool? ?? true,
    hasAccount: map['user_id'] != null,
  );

  // Only the columns a doctor is allowed to change (see schema.sql).
  Map<String, dynamic> toEditableMap() => {
    'specialty': specialty,
    'bio': bio,
    'price': consultationPrice,
    'languages': languages,
    'is_available': isAvailable,
  };
}
