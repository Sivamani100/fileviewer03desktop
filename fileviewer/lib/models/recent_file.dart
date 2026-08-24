import '../core/constants/file_types.dart';

class RecentFile {
  final String path;
  final String name;
  final FileType type;
  final int openedAt;
  final int size;

  const RecentFile({
    required this.path,
    required this.name,
    required this.type,
    required this.openedAt,
    required this.size,
  });

  RecentFile copyWith({
    String? path,
    String? name,
    FileType? type,
    int? openedAt,
    int? size,
  }) {
    return RecentFile(
      path: path ?? this.path,
      name: name ?? this.name,
      type: type ?? this.type,
      openedAt: openedAt ?? this.openedAt,
      size: size ?? this.size,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'path': path,
      'name': name,
      'type': type.toString().split('.').last,
      'openedAt': openedAt,
      'size': size,
    };
  }

  factory RecentFile.fromJson(Map<String, dynamic> json) {
    return RecentFile(
      path: json['path'] as String,
      name: json['name'] as String,
      type: FileType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => FileType.unknown,
      ),
      openedAt: json['openedAt'] as int,
      size: json['size'] as int,
    );
  }

  DateTime get openedDateTime => DateTime.fromMillisecondsSinceEpoch(openedAt);

  @override
  String toString() {
    return 'RecentFile(name: $name, path: $path, openedAt: $openedAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RecentFile && other.path == path;
  }

  @override
  int get hashCode => path.hashCode;
}
