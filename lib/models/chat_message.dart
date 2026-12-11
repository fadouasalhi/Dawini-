// models\chat_message.dart

enum SenderRole { patient, doctor }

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

  factory ChatMessage.fromMap(Map<String, dynamic> map) => ChatMessage(
    id: map['id'] as String,
    consultationId: map['consultation_id'] as String,
    senderRole: SenderRole.values.byName(map['sender_role'] as String),
    text: map['text'] as String,
    timestamp: DateTime.parse(map['created_at'] as String).toLocal(),
  );
}
