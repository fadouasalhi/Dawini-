// models\consultation.dart

import 'chat_message.dart';

enum ConsultationStatus { pending, active, closed }

class Consultation {
  final String id;
  final String doctorId;
  final String patientProfileId;
  // Copied when the consultation starts, because the doctor's phone does not
  // have the patient's local profiles.
  final String patientName;
  final String patientPhoto;
  final ConsultationStatus status;
  final double paidAmount;
  final DateTime createdAt;
  final List<ChatMessage> messages;

  const Consultation({
    required this.id,
    required this.doctorId,
    required this.patientProfileId,
    required this.patientName,
    this.patientPhoto = 'assets/images/mama.jpg',
    required this.status,
    required this.paidAmount,
    required this.createdAt,
    required this.messages,
  });

  // Last message, or the start when nobody has written yet.
  DateTime get lastActivity =>
      messages.isEmpty ? createdAt : messages.last.timestamp;

  Consultation copyWith({
    ConsultationStatus? status,
    List<ChatMessage>? messages,
  }) {
    return Consultation(
      id: id,
      doctorId: doctorId,
      patientProfileId: patientProfileId,
      patientName: patientName,
      patientPhoto: patientPhoto,
      status: status ?? this.status,
      paidAmount: paidAmount,
      createdAt: createdAt,
      messages: messages ?? this.messages,
    );
  }

  // Row from the Supabase "consultations" table. Messages come from their own
  // table and are added by DoctorsCubit.
  factory Consultation.fromMap(Map<String, dynamic> map) => Consultation(
    id: map['id'] as String,
    doctorId: map['doctor_id'] as String,
    patientProfileId: map['patient_profile_id'] as String,
    patientName: map['patient_name'] as String,
    patientPhoto: (map['patient_photo'] as String?) ?? 'assets/images/mama.jpg',
    status: ConsultationStatus.values.byName(map['status'] as String),
    paidAmount: (map['paid_amount'] as num?)?.toDouble() ?? 0,
    createdAt: DateTime.parse(map['created_at'] as String).toLocal(),
    messages: const [],
  );
}
