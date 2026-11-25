class Note {
  final String id;
  final String content;

  const Note({required this.id, required this.content});

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'].toString(),
        content: (json['content'] ?? '') as String,
      );

  Map<String, dynamic> toJson() => {'id': id, 'content': content};
}
