class LibraryNotification {
  const LibraryNotification({
    required this.id,
    required this.message,
    required this.isRead,
  });

  final String id;
  final String message;
  final bool isRead;

  factory LibraryNotification.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    final content = data is Map<String, dynamic> ? data : json;
    final message =
        content['message'] ??
        content['body'] ??
        content['title'] ??
        json['message'] ??
        json['body'] ??
        json['title'];
    final id = json['id'];
    if ((id is! String && id is! num) ||
        message is! String ||
        message.trim().isEmpty) {
      throw const FormatException('Invalid notification record.');
    }

    return LibraryNotification(
      id: id.toString(),
      message: message,
      isRead:
          json['read_at'] != null ||
          json['is_read'] == true ||
          json['read'] == true,
    );
  }
}
