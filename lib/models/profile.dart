// lib/models/profile.dart
// ─────────────────────────────────────────────────────────────────────────────
// Profile model – represents a person whose medicines are managed in the app.
// ─────────────────────────────────────────────────────────────────────────────

/// The relationship of the managed person to the caregiver (or themselves).
enum Relationship { me, mother, father, child, other }

/// Extension so we can get a display-friendly string from the enum.
extension RelationshipLabel on Relationship {
  String get label {
    switch (this) {
      case Relationship.me:
        return 'Me';
      case Relationship.mother:
        return 'Mother';
      case Relationship.father:
        return 'Father';
      case Relationship.child:
        return 'Child';
      case Relationship.other:
        return 'Other';
    }
  }
}

/// A person profile in Dawini.
///
/// [id]           – unique identifier (simple string)
/// [name]         – display name
/// [relationship] – the person's relationship to the app user
/// [photoAsset]   – path to a local asset image (e.g. 'assets/images/mama.jpg')
/// [hasConsent]   – whether the person has consented to data being managed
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

  /// Creates a copy of this profile with some fields replaced.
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

  @override
  String toString() => 'Profile($id, $name, $relationship)';
}
