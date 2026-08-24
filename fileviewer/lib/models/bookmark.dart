class Bookmark {
  final String filePath;
  final String fileName;
  final int pageNumber;
  final int createdAt;

  const Bookmark({
    required this.filePath,
    required this.fileName,
    required this.pageNumber,
    required this.createdAt,
  });

  Bookmark copyWith({
    String? filePath,
    String? fileName,
    int? pageNumber,
    int? createdAt,
  }) {
    return Bookmark(
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      pageNumber: pageNumber ?? this.pageNumber,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'filePath': filePath,
      'fileName': fileName,
      'pageNumber': pageNumber,
      'createdAt': createdAt,
    };
  }

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      filePath: json['filePath'] as String,
      fileName: json['fileName'] as String,
      pageNumber: json['pageNumber'] as int,
      createdAt: json['createdAt'] as int,
    );
  }

  DateTime get createdDateTime => DateTime.fromMillisecondsSinceEpoch(createdAt);

  String get uniqueKey => '$filePath#$pageNumber';

  @override
  String toString() {
    return 'Bookmark(fileName: $fileName, page: $pageNumber)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Bookmark && 
           other.filePath == filePath && 
           other.pageNumber == pageNumber;
  }

  @override
  int get hashCode => filePath.hashCode ^ pageNumber.hashCode;
}
