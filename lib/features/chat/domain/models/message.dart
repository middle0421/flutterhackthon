class Message {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;

  Message({
    required this.id,
    required this.text,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory Message.user(String text) => Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: text,
        isUser: true,
      );

  factory Message.ai(String text) => Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: text,
        isUser: false,
      );
}
