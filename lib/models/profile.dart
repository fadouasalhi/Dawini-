// models\profile.dart

enum Relationship { me, mother, father, child, other }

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

  @override
  String toString() => 'Profile($id, $name, $relationship)';
}
