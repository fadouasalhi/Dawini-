// models\profile.dart

enum Relationship { me, mother, father, child, other }

class Profile {
  final String id;
  final String name;
  final Relationship relationship;
  final String photoAsset;
  final bool hasConsent;

  const Profile({
    required this.id,
    required this.name,
    required this.relationship,
    required this.photoAsset,
    required this.hasConsent,
  });

  Profile copyWith({
    String? id,
    String? name,
    Relationship? relationship,
    String? photoAsset,
    bool? hasConsent,
  }) {
    return Profile(
      id: id ?? this.id,
      name: name ?? this.name,
      relationship: relationship ?? this.relationship,
      photoAsset: photoAsset ?? this.photoAsset,
      hasConsent: hasConsent ?? this.hasConsent,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'relationship': relationship.name,
    'photo_asset': photoAsset,
    'has_consent': hasConsent ? 1 : 0, // sqlite has no bool type
  };

  factory Profile.fromMap(Map<String, Object?> map) => Profile(
    id: map['id'] as String,
    name: map['name'] as String,
    relationship: Relationship.values.byName(map['relationship'] as String),
    photoAsset: (map['photo_asset'] as String?) ?? '',
    hasConsent: map['has_consent'] == 1,
  );

  @override
  String toString() => 'Profile($id, $name, $relationship)';
}
