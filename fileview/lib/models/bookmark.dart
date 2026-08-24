class Bookmark {
  final String id;
  final String fileName;
  final String filePath;
  final int pageNumber;
  final DateTime timestamp;
  final String? note;

  Bookmark({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.pageNumber,
    required this.timestamp,
    this.note,
  });

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      id: json['id'] as String,
      fileName: json['fileName'] as String,
      filePath: json['filePath'] as String,
      pageNumber: json['pageNumber'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fileName': fileName,
      'filePath': filePath,
      'pageNumber': pageNumber,
      'timestamp': timestamp.toIso8601String(),
      'note': note,
    };
  }

  Bookmark copyWith({
    String? id,
    String? fileName,
    String? filePath,
    int? pageNumber,
    DateTime? timestamp,
    String? note,
  }) {
    return Bookmark(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      filePath: filePath ?? this.filePath,
      pageNumber: pageNumber ?? this.pageNumber,
      timestamp: timestamp ?? this.timestamp,
      note: note ?? this.note,
    );
  }
}
