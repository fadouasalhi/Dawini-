// Daily check-ins (mood, symptoms, glucose) for every profile.
// Still the dummy data in memory, the sqflite version will keep the same methods.

import '../data/dummy_data.dart';
import '../models/check_in.dart';

class CheckInRepository {
  final List<CheckIn> _checkIns = List.of(seedCheckIns);

  Future<List<CheckIn>> fetchCheckIns() async => List.of(_checkIns);

  // One check-in per profile per day: a new one replaces today's.
  Future<void> saveCheckIn(CheckIn checkIn) async {
    _checkIns.removeWhere((c) => CheckIn.sameDay(c, checkIn));
    _checkIns.add(checkIn);
  }
}
