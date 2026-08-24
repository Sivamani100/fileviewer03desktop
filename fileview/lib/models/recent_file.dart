class RecentFile {
  final String fileName;
  final String filePath;
  final int fileSize;
  final DateTime lastOpenedAt;

  RecentFile({
    required this.fileName,
    required this.filePath,
    required this.fileSize,
    required this.lastOpenedAt,
  });

  factory RecentFile.fromJson(Map<String, dynamic> json) {
    return RecentFile(
      fileName: json['fileName'] as String,
      filePath: json['filePath'] as String,
      fileSize: json['fileSize'] as int,
      lastOpenedAt: DateTime.parse(json['lastOpenedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fileName': fileName,
      'filePath': filePath,
      'fileSize': fileSize,
      'lastOpenedAt': lastOpenedAt.toIso8601String(),
    };
  }

  String get formattedSize {
    if (fileSize < 1024) {
      return '$fileSize B';
    } else if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    } else if (fileSize < 1024 * 1024 * 1024) {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(fileSize / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
    }
  }

  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(lastOpenedAt);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'Just now';
        }
        return '${difference.inMinutes} min ago';
      }
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${lastOpenedAt.day}/${lastOpenedAt.month}/${lastOpenedAt.year}';
    }
  }
}
