// All care profiles and which one is selected right now.

import 'package:equatable/equatable.dart';
import '../../models/profile.dart';

class ProfilesState extends Equatable {
  final List<Profile> profiles;
  final String activeProfileId;

  const ProfilesState({
    this.profiles = const [],
    this.activeProfileId = '',
  });

  // Falls back to the first profile if the id is not found.
  Profile get activeProfile =>
      profiles.where((p) => p.id == activeProfileId).firstOrNull ??
      profiles.first;

  Profile? profileById(String id) =>
      profiles.where((p) => p.id == id).firstOrNull;

  ProfilesState copyWith({List<Profile>? profiles, String? activeProfileId}) {
    return ProfilesState(
      profiles: profiles ?? this.profiles,
      activeProfileId: activeProfileId ?? this.activeProfileId,
    );
  }

  @override
  List<Object?> get props => [profiles, activeProfileId];
}
