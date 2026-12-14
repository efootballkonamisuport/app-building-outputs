class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;

  String get displayTitle => title.trim().isEmpty ? 'Untitled note' : title.trim();

  String get preview {
    final text = body.trim().replaceAll(RegExp(r'\s+'), ' ');
    return text.isEmpty ? 'No additional text' : text;
  }
}
