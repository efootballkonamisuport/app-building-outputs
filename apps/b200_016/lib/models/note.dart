class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isFavorite;

  Note copyWith({
    String? title,
    String? body,
    bool? isFavorite,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }
}
