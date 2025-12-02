class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<ChatSource> sources;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    required this.sources,
  });
}

class ChatSource {
  final String type;
  final String title;
  final String? url;
  final int? page;
  final String snippet;

  ChatSource({
    required this.type,
    required this.title,
    this.url,
    this.page,
    required this.snippet,
  });

  factory ChatSource.fromJson(Map<String, dynamic> json) {
    return ChatSource(
      type: json['type'],
      title: json['title'],
      url: json['url'],
      page: json['page'],
      snippet: json['snippet'],
    );
  }
}
