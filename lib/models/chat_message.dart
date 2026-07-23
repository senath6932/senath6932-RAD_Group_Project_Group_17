enum MessageSender {
  user,
  ai,
}

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.sender,
    required this.timestamp,
  });

  final String text;
  final MessageSender sender;
  final DateTime timestamp;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'text': text,
      'sender': sender.name,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      text: (map['text'] ?? '').toString(),
      sender: _parseSender(map['sender']),
      timestamp: DateTime.tryParse((map['timestamp'] ?? '').toString()) ?? DateTime.now(),
    );
  }

  static MessageSender _parseSender(dynamic value) {
    final String raw = (value ?? '').toString().toLowerCase().trim();
    if (raw == MessageSender.ai.name) {
      return MessageSender.ai;
    }
    return MessageSender.user;
  }
}
