// Doctors list and consultations (with their chat messages).

import 'package:equatable/equatable.dart';

import '../../models/consultation.dart';
import '../../models/doctor.dart';

class DoctorsState extends Equatable {
  final List<Doctor> doctors;
  final List<Consultation> consultations; // newest first

  const DoctorsState({this.doctors = const [], this.consultations = const []});

  DoctorsState copyWith({
    List<Doctor>? doctors,
    List<Consultation>? consultations,
  }) {
    return DoctorsState(
      doctors: doctors ?? this.doctors,
      consultations: consultations ?? this.consultations,
    );
  }

  @override
  List<Object?> get props => [doctors, consultations];

  Doctor? doctorById(String? id) =>
      doctors.where((d) => d.id == id).firstOrNull;

  Consultation? consultationById(String id) =>
      consultations.where((c) => c.id == id).firstOrNull;

  List<Consultation> consultationsForDoctor(String doctorId) =>
      consultations.where((c) => c.doctorId == doctorId).toList();

  List<Consultation> consultationsForPatient(String profileId) =>
      consultations.where((c) => c.patientProfileId == profileId).toList();
}
