// Adds profiles, switches the active one and toggles family consent.

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/profile.dart';
import '../../repositories/profile_repository.dart';
import 'profiles_state.dart';

class ProfilesCubit extends Cubit<ProfilesState> {
  final ProfileRepository _repository;

  ProfilesCubit(this._repository) : super(const ProfilesState());

  Future<void> load() async {
    final profiles = await _repository.fetchProfiles();
    final activeId = await _repository.fetchActiveId();
    emit(ProfilesState(profiles: profiles, activeProfileId: activeId));
  }

  // Remembered, so the app reopens on the same person.
  Future<void> switchProfile(Profile profile) async {
    emit(state.copyWith(activeProfileId: profile.id));
    await _repository.saveActiveId(profile.id);
  }

  // "I take medicines": show the user's own profile, not the family member
  // that was selected before.
  Future<void> switchToMe() async {
    final me = state.profiles
        .where((p) => p.relationship == Relationship.me)
        .firstOrNull;
    if (me != null) await switchProfile(me);
  }

  Future<void> addProfile(Profile profile) async {
    emit(state.copyWith(profiles: [...state.profiles, profile]));
    await _repository.addProfile(profile);
  }

  Future<void> setConsent(String profileId, bool hasConsent) async {
    final current = state.profileById(profileId);
    if (current == null) return;
    final updated = current.copyWith(hasConsent: hasConsent);
    emit(
      state.copyWith(
        profiles: [
          for (final p in state.profiles) p.id == profileId ? updated : p,
        ],
      ),
    );
    await _repository.updateProfile(updated);
  }
}
