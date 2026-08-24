import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import '../constants/app_colors.dart';
import '../constants/file_types.dart';

class FileHelpers {
  static FileType getFileType(String filePath) {
    final extension = path.extension(filePath);
    return FileTypeConfig.getFileType(extension);
  }

  static bool isDirectory(String path) {
    try {
      return FileSystemEntity.isDirectorySync(path);
    } catch (e) {
      return false;
    }
  }

  static String getFileName(String filePath) {
    return path.basename(filePath);
  }

  static String getFileExtension(String filePath) {
    return path.extension(filePath).toLowerCase();
  }

  static String getParentPath(String filePath) {
    return path.dirname(filePath);
  }

  static Color getFileColor(FileType type) {
    switch (type) {
      case FileType.pdf:
        return AppColors.pdfColor;
      case FileType.image:
        return AppColors.imageColor;
      case FileType.video:
        return AppColors.videoColor;
      case FileType.audio:
        return AppColors.audioColor;
      case FileType.doc:
        return AppColors.docColor;
      case FileType.sheet:
        return AppColors.sheetColor;
      case FileType.archive:
        return AppColors.archiveColor;
      case FileType.apk:
        return AppColors.apkColor;
      case FileType.folder:
        return AppColors.folderColor;
      case FileType.unknown:
        return AppColors.unknownColor;
    }
  }

  static IconData getFileIcon(FileType type) {
    switch (type) {
      case FileType.pdf:
        return Icons.picture_as_pdf;
      case FileType.image:
        return Icons.image;
      case FileType.video:
        return Icons.video_file;
      case FileType.audio:
        return Icons.audio_file;
      case FileType.doc:
        return Icons.description;
      case FileType.sheet:
        return Icons.table_chart;
      case FileType.archive:
        return Icons.folder_zip;
      case FileType.apk:
        return Icons.android;
      case FileType.folder:
        return Icons.folder;
      case FileType.unknown:
        return Icons.insert_drive_file;
    }
  }

  static String formatFileSize(int bytes) {
    if (bytes < 0) return 'Unknown';
    if (bytes == 0) return '0 B';
    
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    var i = (bytes.bitLength ~/ 10).clamp(0, suffixes.length - 1);
    
    if (i == 0) return '$bytes B';
    
    final size = bytes / (1 << (i * 10));
    return '${size.toStringAsFixed(i > 2 ? 2 : 1)} ${suffixes[i]}';
  }

  static String getMimeType(String filePath) {
    final ext = getFileExtension(filePath);
    final mimeTypes = {
      '.pdf': 'application/pdf',
      '.jpg': 'image/jpeg',
      '.jpeg': 'image/jpeg',
      '.png': 'image/png',
      '.gif': 'image/gif',
      '.mp4': 'video/mp4',
      '.mp3': 'audio/mpeg',
      '.doc': 'application/msword',
      '.docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      '.xls': 'application/vnd.ms-excel',
      '.xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      '.zip': 'application/zip',
      '.apk': 'application/vnd.android.package-archive',
    };
    return mimeTypes[ext] ?? 'application/octet-stream';
  }

  static Future<int> calculateDirectorySize(String dirPath) async {
    int totalSize = 0;
    try {
      final dir = Directory(dirPath);
      await for (final entity in dir.list(recursive: true, followLinks: false)) {
        if (entity is File) {
          try {
            totalSize += await entity.length();
          } catch (_) {}
        }
      }
    } catch (_) {}
    return totalSize;
  }

  static Future<int> countFilesInDirectory(String dirPath) async {
    int count = 0;
    try {
      final dir = Directory(dirPath);
      await for (final entity in dir.list(recursive: false, followLinks: false)) {
        count++;
      }
    } catch (_) {}
    return count;
  }

  static Future<List<FileSystemEntity>> listDirectory(String dirPath) async {
    try {
      final dir = Directory(dirPath);
      if (!await dir.exists()) {
        return [];
      }
      final entities = await dir.list().toList();
      
      // Sort: folders first, then files alphabetically
      entities.sort((a, b) {
        final aIsDir = a is Directory;
        final bIsDir = b is Directory;
        
        if (aIsDir && !bIsDir) return -1;
        if (!aIsDir && bIsDir) return 1;
        
        return path.basename(a.path).toLowerCase().compareTo(
          path.basename(b.path).toLowerCase()
        );
      });
      
      return entities;
    } catch (e) {
      return [];
    }
  }

  static bool isHidden(String filePath) {
    final fileName = path.basename(filePath);
    return fileName.startsWith('.') || fileName.startsWith('_');
  }

  static Future<bool> deleteFile(String filePath) async {
    try {
      final entity = FileSystemEntity.typeSync(filePath);
      if (entity == FileSystemEntityType.directory) {
        await Directory(filePath).delete(recursive: true);
      } else if (entity == FileSystemEntityType.file) {
        await File(filePath).delete();
      }
      return true;
    } catch (e) {
      return false;
    }
  }
}
