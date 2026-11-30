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
}
