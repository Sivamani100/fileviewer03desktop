import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import '../core/constants/file_types.dart';
import '../core/utils/file_helpers.dart';
import '../models/file_item.dart';

class StorageInfo {
  final int totalBytes;
  final int freeBytes;
  final int usedBytes;

  const StorageInfo({
    required this.totalBytes,
    required this.freeBytes,
    required this.usedBytes,
  });

  double get usedPercentage => totalBytes > 0 ? usedBytes / totalBytes : 0;

  String get formattedTotal => FileHelpers.formatFileSize(totalBytes);
  String get formattedFree => FileHelpers.formatFileSize(freeBytes);
  String get formattedUsed => FileHelpers.formatFileSize(usedBytes);
}

class FileSystemState {
  final List<FileItem> items;
  final bool isLoading;
  final String? error;
  final String currentPath;
  final String sortBy;
  final bool ascending;
  final bool showHidden;

  const FileSystemState({
    this.items = const [],
    this.isLoading = false,
    this.error,
    this.currentPath = '/storage/emulated/0',
    this.sortBy = 'name',
    this.ascending = true,
    this.showHidden = false,
  });

  FileSystemState copyWith({
    List<FileItem>? items,
    bool? isLoading,
    String? error,
    String? currentPath,
    String? sortBy,
    bool? ascending,
    bool? showHidden,
  }) {
    return FileSystemState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      currentPath: currentPath ?? this.currentPath,
      sortBy: sortBy ?? this.sortBy,
      ascending: ascending ?? this.ascending,
      showHidden: showHidden ?? this.showHidden,
    );
  }
}

class FileSystemNotifier extends StateNotifier<FileSystemState> {
  FileSystemNotifier() : super(const FileSystemState());

  Future<void> loadDirectory(String path) async {
    state = state.copyWith(isLoading: true, error: null, currentPath: path);

    try {
      final entities = await FileHelpers.listDirectory(path);
      final items = <FileItem>[];

      for (final entity in entities) {
        try {
          final isDir = entity is Directory;
          final stat = await entity.stat();
          final fileName = FileHelpers.getFileName(entity.path);
          
          if (!state.showHidden && FileHelpers.isHidden(entity.path)) {
            continue;
          }

          items.add(FileItem(
            name: fileName,
            path: entity.path,
            size: isDir ? 0 : stat.size,
            isDirectory: isDir,
            modified: stat.modified,
            type: isDir ? FileType.folder : FileHelpers.getFileType(entity.path),
            extension: isDir ? '' : FileHelpers.getFileExtension(entity.path),
          ));
        } catch (e) {
          // Skip files we can't access
        }
      }

      final sortedItems = _sortItems(items);
      state = state.copyWith(items: sortedItems, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        error: 'Failed to load directory: $e',
        isLoading: false,
      );
    }
  }

  List<FileItem> _sortItems(List<FileItem> items) {
    final sorted = List<FileItem>.from(items);
    
    sorted.sort((a, b) {
      // Always show directories first
      if (a.isDirectory && !b.isDirectory) return -1;
      if (!a.isDirectory && b.isDirectory) return 1;

      int comparison;
      switch (state.sortBy) {
        case 'date':
          comparison = a.modified.compareTo(b.modified);
          break;
        case 'size':
          comparison = a.size.compareTo(b.size);
          break;
        case 'type':
          comparison = a.type.toString().compareTo(b.type.toString());
          break;
        case 'name':
        default:
          comparison = a.name.toLowerCase().compareTo(b.name.toLowerCase());
          break;
      }

      return state.ascending ? comparison : -comparison;
    });

    return sorted;
  }

  void setSortBy(String sortBy) {
    if (state.sortBy == sortBy) {
      state = state.copyWith(ascending: !state.ascending);
    } else {
      state = state.copyWith(sortBy: sortBy, ascending: true);
    }
    final sortedItems = _sortItems(state.items);
    state = state.copyWith(items: sortedItems);
  }

  void toggleShowHidden() {
    state = state.copyWith(showHidden: !state.showHidden);
    loadDirectory(state.currentPath);
  }

  Future<void> refresh() async {
    await loadDirectory(state.currentPath);
  }

  Future<bool> deleteFile(String filePath) async {
    try {
      final success = await FileHelpers.deleteFile(filePath);
      if (success) {
        await refresh();
      }
      return success;
    } catch (e) {
      return false;
    }
  }

  List<FileItem> searchFiles(String query) {
    final lowerQuery = query.toLowerCase();
    return state.items.where((item) {
      return item.name.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}

final fileSystemProvider = StateNotifierProvider<FileSystemNotifier, FileSystemState>((ref) {
  return FileSystemNotifier();
});

final storageInfoProvider = FutureProvider<StorageInfo>((ref) async {
  try {
    final result = await Process.run('df', ['/storage/emulated/0']);
    if (result.exitCode == 0) {
      final lines = result.stdout.toString().split('\n');
      if (lines.length > 1) {
        final parts = lines[1].trim().split(RegExp(r'\s+'));
        if (parts.length >= 4) {
          final total = int.tryParse(parts[1]) ?? 0;
          final used = int.tryParse(parts[2]) ?? 0;
          final available = int.tryParse(parts[3]) ?? 0;
          
          // df returns values in 1K blocks
          return StorageInfo(
            totalBytes: total * 1024,
            freeBytes: available * 1024,
            usedBytes: used * 1024,
          );
        }
      }
    }
  } catch (e) {
    // Fallback to default values
  }

  // Return default/fallback storage info
  return const StorageInfo(
    totalBytes: 64 * 1024 * 1024 * 1024, // 64GB
    freeBytes: 32 * 1024 * 1024 * 1024,  // 32GB free
    usedBytes: 32 * 1024 * 1024 * 1024,  // 32GB used
  );
});

final directoryProvider = FutureProvider.family<List<FileItem>, String>((ref, path) async {
  final notifier = FileSystemNotifier();
  await notifier.loadDirectory(path);
  return notifier.state.items;
});

final filesByTypeProvider = FutureProvider.family<List<FileItem>, FileType>((ref, fileType) async {
  final List<FileItem> results = [];
  final rootPath = '/storage/emulated/0';
  
  final extensions = FileTypeConfig.extensions[fileType] ?? [];
  
  Future<void> scanDirectory(String dirPath) async {
    try {
      final dir = Directory(dirPath);
      await for (final entity in dir.list(recursive: false, followLinks: false)) {
        try {
          if (entity is File) {
            final ext = path.extension(entity.path).toLowerCase();
            if (extensions.contains(ext)) {
              final stat = await entity.stat();
              results.add(FileItem(
                name: path.basename(entity.path),
                path: entity.path,
                size: stat.size,
                isDirectory: false,
                modified: stat.modified,
                type: fileType,
                extension: ext,
              ));
            }
          } else if (entity is Directory) {
            // Limit recursion depth for performance
            if (!entity.path.contains('/Android') && 
                !entity.path.contains('/.')) {
              await scanDirectory(entity.path);
            }
          }
        } catch (e) {
          // Skip inaccessible files
        }
      }
    } catch (e) {
      // Skip inaccessible directories
    }
  }

  await scanDirectory(rootPath);
  
  // Sort by modified date, newest first
  results.sort((a, b) => b.modified.compareTo(a.modified));
  
  return results;
});
