import 'dart:convert';

class RecentPdf {
  final String id;
  final String title;
  final String path;
  final int lastOpenedAtMillis;
  final bool isFavorite;

  const RecentPdf({
    required this.id,
    required this.title,
    required this.path,
    required this.lastOpenedAtMillis,
    required this.isFavorite,
  });

  RecentPdf copyWith({
    String? title,
    String? path,
    int? lastOpenedAtMillis,
    bool? isFavorite,
  }) {
    return RecentPdf(
      id: id,
      title: title ?? this.title,
      path: path ?? this.path,
      lastOpenedAtMillis: lastOpenedAtMillis ?? this.lastOpenedAtMillis,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'path': path,
      'lastOpenedAtMillis': lastOpenedAtMillis,
      'isFavorite': isFavorite,
    };
  }

  String toJson() => jsonEncode(toMap());

  static RecentPdf fromMap(Map<String, dynamic> map) {
    return RecentPdf(
      id: map['id'] as String,
      title: map['title'] as String,
      path: map['path'] as String,
      lastOpenedAtMillis: map['lastOpenedAtMillis'] as int,
      isFavorite: (map['isFavorite'] as bool?) ?? false,
    );
  }

  static RecentPdf fromJson(String json) {
    return fromMap(jsonDecode(json) as Map<String, dynamic>);
  }
}

