// Doctors and teleconsultations. This is the only data that goes online
// (Supabase), and only after the patient agrees at payment.

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/dummy_data.dart';
import '../models/chat_message.dart';
import '../models/consultation.dart';
import '../models/doctor.dart';
import '../models/profile.dart';

abstract class DoctorRepository {
  Future<List<Doctor>> fetchDoctors();

  // Live lists, already filtered by the security rules: a patient gets their
  // own consultations, a doctor gets the ones sent to them.
  Stream<List<Consultation>> watchConsultations();
  Stream<List<ChatMessage>> watchMessages();

  Future<Consultation> createConsultation(Doctor doctor, Profile patient);
  Future<ChatMessage> sendMessage(
    String consultationId,
    SenderRole role,
    String text,
  );
  Future<void> closeConsultation(String consultationId);
  Future<void> updateDoctor(Doctor doctor);
}

class SupabaseDoctorRepository implements DoctorRepository {
  SupabaseClient get _db => Supabase.instance.client;

  @override
  Future<List<Doctor>> fetchDoctors() async {
    final rows = await _db.from('doctors').select().order('name');
    return rows.map(Doctor.fromMap).toList();
  }

  @override
  Stream<List<Consultation>> watchConsultations() => _db
      .from('consultations')
      .stream(primaryKey: ['id'])
      .order('created_at')
      .map((rows) => rows.map(Consultation.fromMap).toList());

  @override
  Stream<List<ChatMessage>> watchMessages() => _db
      .from('messages')
      .stream(primaryKey: ['id'])
      .order('created_at', ascending: true)
      .map((rows) => rows.map(ChatMessage.fromMap).toList());

  @override
  Future<Consultation> createConsultation(
    Doctor doctor,
    Profile patient,
  ) async {
    final row = await _db
        .from('consultations')
        .insert({
          'doctor_id': doctor.id,
          'patient_profile_id': patient.id,
          'patient_name': patient.name,
          'patient_photo': patient.photoAsset,
          'status': 'active',
          'paid_amount': doctor.consultationPrice,
        })
        .select()
        .single();
    return Consultation.fromMap(row);
  }

  @override
  Future<ChatMessage> sendMessage(
    String consultationId,
    SenderRole role,
    String text,
  ) async {
    final row = await _db
        .from('messages')
        .insert({
          'consultation_id': consultationId,
          'sender_role': role.name,
          'text': text,
        })
        .select()
        .single();
    return ChatMessage.fromMap(row);
  }

  @override
  Future<void> closeConsultation(String consultationId) async {
    await _db
        .from('consultations')
        .update({'status': 'closed'})
        .eq('id', consultationId);
  }

  @override
  Future<void> updateDoctor(Doctor doctor) async {
    await _db
        .from('doctors')
        .update(doctor.toEditableMap())
        .eq('id', doctor.id);
  }
}

// Same behaviour without a server, used by the unit tests.
class MemoryDoctorRepository implements DoctorRepository {
  final List<Doctor> _doctors = List.of(seedDoctors);
  final List<Consultation> _consultations = [
    for (final c in seedConsultations) c.copyWith(messages: const []),
  ];
  final List<ChatMessage> _messages = [
    for (final c in seedConsultations) ...c.messages,
  ];
  final _consultationsCtrl = StreamController<List<Consultation>>.broadcast();
  final _messagesCtrl = StreamController<List<ChatMessage>>.broadcast();
  int _nextId = 1;

  String _id(String prefix) => '${prefix}_${_nextId++}';

  @override
  Future<List<Doctor>> fetchDoctors() async => List.of(_doctors);

  // Like Supabase streams: the current list first, then every change.
  @override
  Stream<List<Consultation>> watchConsultations() async* {
    yield List.of(_consultations);
    yield* _consultationsCtrl.stream;
  }

  @override
  Stream<List<ChatMessage>> watchMessages() async* {
    yield List.of(_messages);
    yield* _messagesCtrl.stream;
  }

  @override
  Future<Consultation> createConsultation(
    Doctor doctor,
    Profile patient,
  ) async {
    final c = Consultation(
      id: _id('c'),
      doctorId: doctor.id,
      patientProfileId: patient.id,
      patientName: patient.name,
      patientPhoto: patient.photoAsset,
      status: ConsultationStatus.active,
      paidAmount: doctor.consultationPrice,
      createdAt: DateTime.now(),
      messages: const [],
    );
    _consultations.add(c);
    _consultationsCtrl.add(List.of(_consultations));
    return c;
  }

  @override
  Future<ChatMessage> sendMessage(
    String consultationId,
    SenderRole role,
    String text,
  ) async {
    final m = ChatMessage(
      id: _id('m'),
      consultationId: consultationId,
      senderRole: role,
      text: text,
      timestamp: DateTime.now(),
    );
    _messages.add(m);
    _messagesCtrl.add(List.of(_messages));
    return m;
  }

  @override
  Future<void> closeConsultation(String consultationId) async {
    final i = _consultations.indexWhere((c) => c.id == consultationId);
    if (i == -1) return;
    _consultations[i] = _consultations[i].copyWith(
      status: ConsultationStatus.closed,
    );
    _consultationsCtrl.add(List.of(_consultations));
  }

  @override
  Future<void> updateDoctor(Doctor doctor) async {
    final i = _doctors.indexWhere((d) => d.id == doctor.id);
    if (i != -1) _doctors[i] = doctor;
  }
}
