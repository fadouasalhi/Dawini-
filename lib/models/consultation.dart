// lib/models/consultation.dart
// ─────────────────────────────────────────────────────────────────────────────
// Consultation model – a simulated teleconsultation session.
// ─────────────────────────────────────────────────────────────────────────────

import 'chat_message.dart';

/// Lifecycle status of a consultation.
enum ConsultationStatus { pending, active, closed }

/// A simulated teleconsultation between a patient profile and a [Doctor].
class Consultation {
  final String id;
  final String doctorId;
  final String patientProfileId;
  final ConsultationStatus status;
  final double paidAmount;
  final DateTime createdAt;
  final List<ChatMessage> messages;

  const Consultation({
    required this.id,
    required this.doctorId,
    required this.patientProfileId,
    required this.status,
    required this.paidAmount,
    required this.createdAt,
    required this.messages,
  });

  Consultation copyWith({
    String? id,
    String? doctorId,
    String? patientProfileId,
    ConsultationStatus? status,
    double? paidAmount,
    DateTime? createdAt,
    List<ChatMessage>? messages,
  }) {
    return Consultation(
      id: id ?? this.id,
      doctorId: doctorId ?? this.doctorId,
      patientProfileId: patientProfileId ?? this.patientProfileId,
      status: status ?? this.status,
      paidAmount: paidAmount ?? this.paidAmount,
      createdAt: createdAt ?? this.createdAt,
      messages: messages ?? this.messages,
    );
  }
}
