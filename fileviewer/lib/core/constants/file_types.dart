enum FileType {
  pdf,
  image,
  video,
  audio,
  doc,
  sheet,
  archive,
  apk,
  folder,
  unknown,
}

class FileTypeConfig {
  static final Map<FileType, List<String>> extensions = {
    FileType.pdf: ['.pdf'],
    FileType.image: ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp', '.heic', '.heif', '.svg', '.tiff', '.ico'],
    FileType.video: ['.mp4', '.mkv', '.avi', '.mov', '.wmv', '.3gp', '.webm', '.flv', '.m4v', '.mpg', '.mpeg'],
    FileType.audio: ['.mp3', '.wav', '.aac', '.flac', '.ogg', '.m4a', '.wma', '.opus', '.aiff'],
    FileType.doc: ['.doc', '.docx', '.txt', '.rtf', '.odt', '.pages', '.tex', '.md'],
    FileType.sheet: ['.xls', '.xlsx', '.csv', '.ods', '.numbers'],
    FileType.archive: ['.zip', '.rar', '.7z', '.tar', '.gz', '.bz2', '.xz', '.tgz'],
    FileType.apk: ['.apk'],
    FileType.folder: [],
    FileType.unknown: [],
  };

  static FileType getFileType(String? extension) {
    if (extension == null || extension.isEmpty) return FileType.unknown;
    
    final ext = extension.toLowerCase();
    if (!ext.startsWith('.')) {
      return FileType.unknown;
    }

    for (final entry in extensions.entries) {
      if (entry.value.contains(ext)) {
        return entry.key;
      }
    }
    return FileType.unknown;
  }

  static bool isPdf(String? extension) {
    return getFileType(extension) == FileType.pdf;
  }

  static bool isImage(String? extension) {
    return getFileType(extension) == FileType.image;
  }

  static bool isVideo(String? extension) {
    return getFileType(extension) == FileType.video;
  }

  static bool isAudio(String? extension) {
    return getFileType(extension) == FileType.audio;
  }
}
