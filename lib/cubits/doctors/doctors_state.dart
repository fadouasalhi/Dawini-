// Doctors list and consultations (with their chat messages).

import 'package:equatable/equatable.dart';

import '../../models/consultation.dart';
import '../../models/doctor.dart';

class DoctorsState extends Equatable {
  final List<Doctor> doctors;
  final List<Consultation> consultations; // latest activity first
  final bool offline; // last call to Supabase failed
  final String? errorKey;
  // Goes up on every new error so the SnackBar shows even for the same text.
  final int errorCount;

  const DoctorsState({
    this.doctors = const [],
    this.consultations = const [],
    this.offline = false,
    this.errorKey,
    this.errorCount = 0,
  });

  DoctorsState copyWith({
    List<Doctor>? doctors,
    List<Consultation>? consultations,
    bool? offline,
    String? errorKey,
    int? errorCount,
  }) {
    return DoctorsState(
      doctors: doctors ?? this.doctors,
      consultations: consultations ?? this.consultations,
      offline: offline ?? this.offline,
      errorKey: errorKey ?? this.errorKey,
      errorCount: errorCount ?? this.errorCount,
    );
  }

  @override
  List<Object?> get props => [
    doctors,
    consultations,
    offline,
    errorKey,
    errorCount,
  ];

  Doctor? doctorById(String? id) =>
      doctors.where((d) => d.id == id).firstOrNull;

  Consultation? consultationById(String id) =>
      consultations.where((c) => c.id == id).firstOrNull;

  List<Consultation> consultationsForDoctor(String doctorId) =>
      consultations.where((c) => c.doctorId == doctorId).toList();

  List<Consultation> consultationsForProfiles(Set<String> profileIds) =>
      consultations
          .where((c) => profileIds.contains(c.patientProfileId))
          .toList();

  // The chat already open with this doctor for this person, if any.
  Consultation? openConsultation(String doctorId, String profileId) =>
      consultations
          .where(
            (c) =>
                c.doctorId == doctorId &&
                c.patientProfileId == profileId &&
                c.status != ConsultationStatus.closed,
          )
          .firstOrNull;
}
