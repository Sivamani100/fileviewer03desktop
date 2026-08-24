import '../core/constants/file_types.dart';

class FileItem {
  final String name;
  final String path;
  final int size;
  final bool isDirectory;
  final DateTime modified;
  final FileType type;
  final String extension;

  const FileItem({
    required this.name,
    required this.path,
    required this.size,
    required this.isDirectory,
    required this.modified,
    required this.type,
    required this.extension,
  });

  FileItem copyWith({
    String? name,
    String? path,
    int? size,
    bool? isDirectory,
    DateTime? modified,
    FileType? type,
    String? extension,
  }) {
    return FileItem(
      name: name ?? this.name,
      path: path ?? this.path,
      size: size ?? this.size,
      isDirectory: isDirectory ?? this.isDirectory,
      modified: modified ?? this.modified,
      type: type ?? this.type,
      extension: extension ?? this.extension,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'path': path,
      'size': size,
      'isDirectory': isDirectory,
      'modified': modified.millisecondsSinceEpoch,
      'type': type.toString().split('.').last,
      'extension': extension,
    };
  }

  factory FileItem.fromJson(Map<String, dynamic> json) {
    return FileItem(
      name: json['name'] as String,
      path: json['path'] as String,
      size: json['size'] as int,
      isDirectory: json['isDirectory'] as bool,
      modified: DateTime.fromMillisecondsSinceEpoch(json['modified'] as int),
      type: FileType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => FileType.unknown,
      ),
      extension: json['extension'] as String,
    );
  }

  @override
  String toString() {
    return 'FileItem(name: $name, path: $path, size: $size, isDirectory: $isDirectory, type: $type)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FileItem && other.path == path;
  }

  @override
  int get hashCode => path.hashCode;
}
