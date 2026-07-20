enum ChatSender { user, assistant }

class ChatMessage {
  final String id;
  final String text;
  final ChatSender sender;
  final DateTime dateTime;

  ChatMessage({
    required this.id,
    required this.text,
    required this.sender,
    required this.dateTime,
  });
}
