// All care profiles and which one is selected right now.

import 'package:equatable/equatable.dart';

import '../../models/profile.dart';

class ProfilesState extends Equatable {
  final List<Profile> profiles;
  final String activeProfileId;

  // True after "I take medicines": only the user's own profile is shown.
  final bool selfOnly;

  const ProfilesState({
    this.profiles = const [],
    this.activeProfileId = '',
    this.selfOnly = false,
  });

  // Falls back to the first profile if the id is not found.
  Profile get activeProfile =>
      profiles.where((p) => p.id == activeProfileId).firstOrNull ??
      profiles.first;

  // The people listed on the Profiles page.
  List<Profile> get visibleProfiles => selfOnly
      ? profiles.where((p) => p.relationship == Relationship.me).toList()
      : profiles;

  Profile? profileById(String id) =>
      profiles.where((p) => p.id == id).firstOrNull;

  ProfilesState copyWith({
    List<Profile>? profiles,
    String? activeProfileId,
    bool? selfOnly,
  }) {
    return ProfilesState(
      profiles: profiles ?? this.profiles,
      activeProfileId: activeProfileId ?? this.activeProfileId,
      selfOnly: selfOnly ?? this.selfOnly,
    );
  }

  @override
  List<Object?> get props => [profiles, activeProfileId, selfOnly];
}
