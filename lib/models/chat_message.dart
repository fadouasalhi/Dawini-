// lib/models/chat_message.dart
// ─────────────────────────────────────────────────────────────────────────────
// ChatMessage model – one message in a simulated teleconsultation chat.
// ─────────────────────────────────────────────────────────────────────────────

/// Who sent a consultation chat message.
enum SenderRole { patient, doctor }

/// A single message inside a [Consultation].
class ChatMessage {
  final String id;
  final String consultationId;
  final SenderRole senderRole;
  final String text;
  final DateTime timestamp;

  const ChatMessage({
    required this.id,
    required this.consultationId,
    required this.senderRole,
    required this.text,
    required this.timestamp,
  });
}
