// Doctors and teleconsultations. Still the dummy data in memory,
// this is the part that will move to Supabase later.

import '../data/dummy_data.dart';
import '../models/chat_message.dart';
import '../models/consultation.dart';
import '../models/doctor.dart';

class DoctorRepository {
  final List<Doctor> _doctors = List.of(seedDoctors);
  final List<Consultation> _consultations = List.of(seedConsultations);

  Future<List<Doctor>> fetchDoctors() async => List.of(_doctors);

  Future<List<Consultation>> fetchConsultations() async =>
      List.of(_consultations);

  Future<void> updateDoctor(Doctor doctor) async {
    final i = _doctors.indexWhere((d) => d.id == doctor.id);
    if (i != -1) _doctors[i] = doctor;
  }

  Future<void> addConsultation(Consultation consultation) async =>
      _consultations.insert(0, consultation);

  Future<void> addMessage(ChatMessage message) async {
    final i = _consultations.indexWhere((c) => c.id == message.consultationId);
    if (i == -1) return;
    final c = _consultations[i];
    _consultations[i] = c.copyWith(messages: [...c.messages, message]);
  }

  Future<void> setStatus(
    String consultationId,
    ConsultationStatus status,
  ) async {
    final i = _consultations.indexWhere((c) => c.id == consultationId);
    if (i != -1) _consultations[i] = _consultations[i].copyWith(status: status);
  }
}
