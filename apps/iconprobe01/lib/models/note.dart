enum NoteTint { paper, sage, amber, rose }

class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.tint,
    required this.pinned,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final NoteTint tint;
  final bool pinned;
  final DateTime createdAt;
  final DateTime updatedAt;

  int get wordCount {
    final String all = '$title $body'.trim();
    if (all.isEmpty) {
      return 0;
    }
    return all.split(RegExp(r'\s+')).where((String w) => w.isNotEmpty).length;
  }

  String get preview {
    return body.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  Note copyWith({
    String? title,
    String? body,
    NoteTint? tint,
    bool? pinned,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      tint: tint ?? this.tint,
      pinned: pinned ?? this.pinned,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
