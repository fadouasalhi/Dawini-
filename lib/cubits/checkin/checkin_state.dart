// Check-ins of all profiles. The getters only look at the active profile.

import 'package:equatable/equatable.dart';

import '../../models/check_in.dart';

class CheckInState extends Equatable {
  final List<CheckIn> checkIns; // newest first
  final String profileId;

  const CheckInState({this.checkIns = const [], this.profileId = ''});

  CheckInState copyWith({List<CheckIn>? checkIns, String? profileId}) {
    return CheckInState(
      checkIns: checkIns ?? this.checkIns,
      profileId: profileId ?? this.profileId,
    );
  }

  @override
  List<Object?> get props => [checkIns, profileId];

  List<CheckIn> get activeCheckIns =>
      checkIns.where((c) => c.profileId == profileId).toList();

  // Oldest first, this is the order the glucose chart needs.
  List<CheckIn> checkInsForPeriod(int days) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final list = activeCheckIns.where((c) => c.date.isAfter(cutoff)).toList();
    list.sort((a, b) => a.date.compareTo(b.date));
    return list;
  }
}
