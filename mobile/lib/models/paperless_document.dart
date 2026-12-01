import 'paperless_note.dart';

class PaperlessDocument {
  final String id;
  final String filename;
  final String? creator;
  final String? author;
  final String? summary;
  final int? pages;
  final String? createdOn;
  final List<Note> notes;

  const PaperlessDocument({
    required this.id,
    required this.filename,
    this.creator,
    this.author,
    this.summary,
    this.pages,
    this.createdOn,
    this.notes = const [],
  });

  factory PaperlessDocument.fromJson(Map<String, dynamic> json) {
    final createdOn = json['createdOn'];
    return PaperlessDocument(
      id: json['id'].toString(),
      filename: (json['filename'] ?? '') as String,
      creator: json['creator'] as String?,
      author: json['author'] as String?,
      summary: json['summary'] as String?,
      pages: (json['pages'] as num?)?.toInt(),
      // Jackson may serialize java.util.Date as ISO string or as epoch millis.
      createdOn: createdOn is num
          ? DateTime.fromMillisecondsSinceEpoch(createdOn.toInt()).toIso8601String()
          : createdOn as String?,
      notes: ((json['notes'] as List?) ?? [])
          .map((n) => Note.fromJson(n as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'filename': filename,
        'creator': creator,
        'author': author,
        'summary': summary,
        'pages': pages,
        'createdOn': createdOn,
        'notes': notes.map((n) => n.toJson()).toList(),
      };

  /// Equivalent to the spread `{...document, filename, author, creator}`
  /// used in the frontend. Nullable fields are passed as-is.
  PaperlessDocument copyWith({
    required String filename,
    required String? author,
    required String? creator,
  }) =>
      PaperlessDocument(
        id: id,
        filename: filename,
        creator: creator,
        author: author,
        summary: summary,
        pages: pages,
        createdOn: createdOn,
        notes: notes,
      );
}
