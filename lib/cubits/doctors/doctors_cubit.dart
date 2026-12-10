// Simulated teleconsultation: start after payment, chat, close,
// and the doctor editing their own profile.

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/chat_message.dart';
import '../../models/consultation.dart';
import '../../models/profile.dart';
import '../../repositories/doctor_repository.dart';
import 'doctors_state.dart';

class DoctorsCubit extends Cubit<DoctorsState> {
  final DoctorRepository _repository;
  // Pending fake replies, cancelled if the Cubit is closed.
  final List<Timer> _replyTimers = [];

  DoctorsCubit(this._repository) : super(const DoctorsState());

  Future<void> load() async {
    final doctors = await _repository.fetchDoctors();
    final consultations = await _repository.fetchConsultations();
    emit(DoctorsState(doctors: doctors, consultations: consultations));
  }

  Future<void> updateDoctorProfile(
    String doctorId, {
    String? specialty,
    String? bio,
    double? consultationPrice,
    List<String>? languages,
    bool? isAvailable,
  }) async {
    final doc = state.doctorById(doctorId);
    if (doc == null) return;
    final updated = doc.copyWith(
      specialty: specialty,
      bio: bio,
      consultationPrice: consultationPrice,
      languages: languages,
      isAvailable: isAvailable,
    );
    emit(
      state.copyWith(
        doctors: [
          for (final d in state.doctors) d.id == doctorId ? updated : d,
        ],
      ),
    );
    await _repository.updateDoctor(updated);
  }

  // Called after the simulated payment. The doctor greets the patient first.
  Future<Consultation> startConsultation(
    String doctorId,
    Profile patient,
  ) async {
    final doc = state.doctors.firstWhere((d) => d.id == doctorId);
    final id = 'c_${DateTime.now().millisecondsSinceEpoch}';
    final consultation = Consultation(
      id: id,
      doctorId: doc.id,
      patientProfileId: patient.id,
      status: ConsultationStatus.active,
      paidAmount: doc.consultationPrice,
      createdAt: DateTime.now(),
      messages: [
        ChatMessage(
          id: 'm_${DateTime.now().millisecondsSinceEpoch}',
          consultationId: id,
          senderRole: SenderRole.doctor,
          text:
              'Hello ${patient.name}, I am ${doc.name}. How can I help you today? (Demo)',
          timestamp: DateTime.now(),
        ),
      ],
    );
    emit(state.copyWith(consultations: [consultation, ...state.consultations]));
    await _repository.addConsultation(consultation);
    return consultation;
  }

  Future<void> sendMessage(
    String consultationId,
    String text,
    SenderRole senderRole,
  ) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final current = state.consultationById(consultationId);
    if (current == null || current.status == ConsultationStatus.closed) return;

    await _addMessage(
      ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        consultationId: consultationId,
        senderRole: senderRole,
        text: trimmed,
        timestamp: DateTime.now(),
      ),
    );

    // Fake doctor reply for the demo, removed when the real chat arrives.
    if (senderRole == SenderRole.patient) {
      _replyTimers.removeWhere((t) => !t.isActive);
      _replyTimers.add(
        Timer(const Duration(seconds: 2), () {
          final c = state.consultationById(consultationId);
          if (c == null || c.status == ConsultationStatus.closed) return;
          _addMessage(
            ChatMessage(
              id: 'msg_auto_${DateTime.now().millisecondsSinceEpoch}',
              consultationId: consultationId,
              senderRole: SenderRole.doctor,
              text: 'Thank you for sharing. Please follow your prescription label and consult a local clinic in an emergency. (Demo reply)',
              timestamp: DateTime.now(),
            ),
          );
        }),
      );
    }
  }

  Future<void> closeConsultation(String consultationId) async {
    if (state.consultationById(consultationId) == null) return;
    emit(
      state.copyWith(
        consultations: [
          for (final c in state.consultations)
            c.id == consultationId
                ? c.copyWith(status: ConsultationStatus.closed)
                : c,
        ],
      ),
    );
    await _repository.setStatus(consultationId, ConsultationStatus.closed);
  }

  Future<void> _addMessage(ChatMessage message) async {
    emit(
      state.copyWith(
        consultations: [
          for (final c in state.consultations)
            c.id == message.consultationId
                ? c.copyWith(messages: [...c.messages, message])
                : c,
        ],
      ),
    );
    await _repository.addMessage(message);
  }

  @override
  Future<void> close() {
    for (final t in _replyTimers) {
      t.cancel();
    }
    return super.close();
  }
}
