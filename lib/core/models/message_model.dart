enum MessageType {
  text,
  audio,
  video,
  image;

  String toJson() => name;
  static MessageType fromJson(String json) => values.firstWhere((e) => e.name == json, orElse: () => MessageType.text);
}

class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String content;
  final MessageType type;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.content,
    required this.type,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      chatId: json['chat_id'] as String,
      senderId: json['sender_id'] as String,
      content: json['content'] as String,
      type: MessageType.fromJson(json['type'] as String? ?? 'text'),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'chat_id': chatId,
      'sender_id': senderId,
      'content': content,
      'type': type.toJson(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
