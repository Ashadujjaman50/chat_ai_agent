import '../../domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  MessageModel({required super.role, required super.text, required super.time});

  factory MessageModel.sampleUser() => MessageModel(
    role: 'user',
    text: 'Hello! What can you help me with?',
    time: DateTime.now(),
  ); // MessageModel

  factory MessageModel.sampleBot() => MessageModel(
    role: 'assistant',
    text: 'Ho there! I am you AI assistant. Ask me anything',
    time: DateTime.now(),
  ); // MessageModel

  Map<String, String> toApiMap() => {'role': role, 'content': text};
}
