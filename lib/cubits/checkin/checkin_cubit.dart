// Saves the daily check-in. Follows the active profile like MedicinesCubit.

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/check_in.dart';
import '../../repositories/checkin_repository.dart';
import '../profiles/profiles_cubit.dart';
import 'checkin_state.dart';

class CheckInCubit extends Cubit<CheckInState> {
  final CheckInRepository _repository;
  late final StreamSubscription _profileSub;

  CheckInCubit(this._repository, ProfilesCubit profilesCubit)
      : super(CheckInState(profileId: profilesCubit.state.activeProfile.id)) {
    _profileSub = profilesCubit.stream.listen((profiles) {
      final id = profiles.activeProfile.id;
      if (id != state.profileId) emit(state.copyWith(profileId: id));
    });
  }

  Future<void> load() async {
    final list = await _repository.fetchCheckIns();
    list.sort((a, b) => b.date.compareTo(a.date));
    emit(state.copyWith(checkIns: list));
  }

  // Saving twice on the same day replaces the first check-in.
  Future<void> addCheckIn(CheckIn checkIn) async {
    final list = [
      ...state.checkIns.where((c) => !CheckIn.sameDay(c, checkIn)),
      checkIn,
    ]..sort((a, b) => b.date.compareTo(a.date));
    emit(state.copyWith(checkIns: list));
    await _repository.saveCheckIn(checkIn);
  }

  @override
  Future<void> close() {
    _profileSub.cancel();
    return super.close();
  }
}
