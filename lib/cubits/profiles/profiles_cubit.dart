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
    final selfOnly = state.selfOnly;
    emit(ProfilesState(profiles: profiles, activeProfileId: activeId));
    // Reset demo data selects Mama again: stay on the user's own profile.
    if (selfOnly) await switchToMe();
  }

  // Remembered, so the app reopens on the same person.
  Future<void> switchProfile(Profile profile) async {
    emit(
      state.copyWith(
        activeProfileId: profile.id,
        // Opening someone else (a tap on their reminder) shows everyone again.
        selfOnly: state.selfOnly && profile.relationship == Relationship.me,
      ),
    );
    await _repository.saveActiveId(profile.id);
  }

  // "I take medicines": show only the user's own profile, not the family
  // members.
  Future<void> switchToMe() async {
    final me = state.profiles
        .where((p) => p.relationship == Relationship.me)
        .firstOrNull;
    if (me == null) return;
    emit(state.copyWith(activeProfileId: me.id, selfOnly: true));
    await _repository.saveActiveId(me.id);
  }

  // "I care for someone": show everyone, on a family member.
  // Returns false when there is no family member yet (one must be added).
  bool switchToCaring() {
    final others = state.profiles.where(
      (p) => p.relationship != Relationship.me,
    );
    if (others.isEmpty) return false;
    switchProfile(
      others.where((p) => p.id == state.activeProfileId).firstOrNull ??
          others.first,
    );
    return true;
  }

  Future<void> addProfile(Profile profile) async {
    emit(state.copyWith(profiles: [...state.profiles, profile]));
    await _repository.addProfile(profile);
  }

  // Removes a family member. The user's own profile is always kept.
  // If that person was selected, another one is selected first.
  Future<void> deleteProfile(String profileId) async {
    final profile = state.profileById(profileId);
    if (profile == null || profile.relationship == Relationship.me) return;
    final left = state.profiles.where((p) => p.id != profileId).toList();
    if (left.isEmpty) return;

    final wasActive = state.activeProfile.id == profileId;
    final nextId = wasActive
        ? (left.where((p) => p.relationship != Relationship.me).firstOrNull ??
                  left.first)
              .id
        : state.activeProfileId;
    emit(state.copyWith(profiles: left, activeProfileId: nextId));
    if (wasActive) await _repository.saveActiveId(nextId);
    await _repository.deleteProfile(profileId);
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
