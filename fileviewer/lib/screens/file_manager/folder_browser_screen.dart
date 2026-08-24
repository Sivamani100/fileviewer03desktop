import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/file_types.dart';
import '../../core/utils/file_helpers.dart';
import '../../core/utils/formatters.dart';
import '../../models/file_item.dart';
import '../../providers/file_system_provider.dart';
import '../../providers/recents_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/file_list_tile.dart';
import '../../widgets/file_card.dart';
import '../../widgets/breadcrumb_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/file_context_menu.dart';

class FolderBrowserScreen extends ConsumerStatefulWidget {
  final String path;
  final String? filterType;

  const FolderBrowserScreen({
    super.key,
    required this.path,
    this.filterType,
  });

  @override
  ConsumerState<FolderBrowserScreen> createState() => _FolderBrowserScreenState();
}

class _FolderBrowserScreenState extends ConsumerState<FolderBrowserScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  String? _currentFilter;

  @override
  void initState() {
    super.initState();
    _currentFilter = widget.filterType;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(fileSystemProvider.notifier).loadDirectory(widget.path);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String get _folderName {
    final name = FileHelpers.getFileName(widget.path);
    if (name == '0' && widget.path.contains('emulated')) {
      return AppStrings.internalStorage;
    }
    return name;
  }

  void _showSortBottomSheet() {
    final currentSort = ref.read(fileSystemProvider).sortBy;
    
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                AppStrings.sortBy,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            ...['name', 'date', 'size', 'type'].map((sort) => ListTile(
              leading: Icon(
                currentSort == sort ? Icons.check_circle : Icons.circle_outlined,
                color: currentSort == sort ? AppColors.primary : null,
              ),
              title: Text(sort.capitalize()),
              onTap: () {
                ref.read(fileSystemProvider.notifier).setSortBy(sort);
                Navigator.pop(context);
              },
            )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _toggleViewMode() {
    final currentView = ref.read(settingsProvider).defaultView;
    final newView = currentView == ViewMode.list ? ViewMode.grid : ViewMode.list;
    ref.read(settingsProvider.notifier).setDefaultView(newView);
  }

  void _showContextMenu(FileItem item) {
    showModalBottomSheet(
      context: context,
      builder: (context) => FileContextMenu(
        fileItem: item,
        onOpen: () {
          Navigator.pop(context);
          _handleFileTap(item);
        },
        onShare: () {
          Navigator.pop(context);
          Share.shareXFiles([XFile(item.path)], text: item.name);
        },
        onCopyPath: () {
          Navigator.pop(context);
          Clipboard.setData(ClipboardData(text: item.path));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Path copied to clipboard')),
          );
        },
        onDetails: () {
          Navigator.pop(context);
          _showFileDetails(item);
        },
        onDelete: () {
          Navigator.pop(context);
          _showDeleteConfirmation(item);
        },
      ),
    );
  }

  void _showFileDetails(FileItem item) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  FileHelpers.getFileIcon(item.type),
                  size: 48,
                  color: FileHelpers.getFileColor(item.type),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        item.extension.toUpperCase(),
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32),
            _buildDetailRow('Path', item.path),
            _buildDetailRow('Size', FileHelpers.formatFileSize(item.size)),
            _buildDetailRow('Modified', Formatters.formatDateDetailed(item.modified)),
            _buildDetailRow('Type', item.type.toString().split('.').last.capitalize()),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(FileItem item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete File'),
        content: Text('Are you sure you want to delete "${item.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await ref.read(fileSystemProvider.notifier).deleteFile(item.path);
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('File deleted')),
                );
              }
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fileState = ref.watch(fileSystemProvider);
    final settings = ref.watch(settingsProvider);
    final isGrid = settings.defaultView == ViewMode.grid;

    var filteredItems = fileState.items;
    
    // Apply type filter
    if (_currentFilter != null) {
      final targetType = FileType.values.firstWhere(
        (t) => t.toString().split('.').last.toLowerCase() == _currentFilter!.toLowerCase(),
        orElse: () => FileType.unknown,
      );
      filteredItems = filteredItems.where((item) => item.type == targetType).toList();
    }

    // Apply search filter
    if (_isSearching && _searchController.text.isNotEmpty) {
      filteredItems = filteredItems
          .where((item) => item.name.toLowerCase().contains(_searchController.text.toLowerCase()))
          .toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search files...',
                  border: InputBorder.none,
                ),
                onChanged: (_) => setState(() {}),
              )
            : Text(_folderName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchController.clear();
                } else {
                  _isSearching = true;
                }
              });
            },
          ),
          if (!_isSearching) ...[
            IconButton(
              icon: const Icon(Icons.sort),
              onPressed: _showSortBottomSheet,
            ),
            IconButton(
              icon: Icon(isGrid ? Icons.view_list : Icons.grid_view),
              onPressed: _toggleViewMode,
            ),
          ],
        ],
      ),
      body: Column(
        children: [
          // Breadcrumb Bar
          if (!_isSearching)
            BreadcrumbBar(
              currentPath: widget.path,
              onPathSelected: (newPath) {
                context.pushReplacement('/files/folder?path=${Uri.encodeComponent(newPath)}');
              },
            ),

          // File List
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => ref.read(fileSystemProvider.notifier).refresh(),
              child: fileState.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredItems.isEmpty
                      ? const EmptyState(
                          icon: Icons.folder_open,
                          title: AppStrings.emptyFolder,
                          subtitle: AppStrings.emptyFolderSubtitle,
                        )
                      : isGrid
                          ? GridView.builder(
                              padding: const EdgeInsets.all(16),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.8,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                              itemCount: filteredItems.length,
                              itemBuilder: (context, index) {
                                final item = filteredItems[index];
                                return FileCard(
                                  fileItem: item,
                                  onTap: () => _handleFileTap(item),
                                  onLongPress: () => _showContextMenu(item),
                                );
                              },
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: filteredItems.length,
                              itemBuilder: (context, index) {
                                final item = filteredItems[index];
                                return FileListTile(
                                  fileItem: item,
                                  onTap: () => _handleFileTap(item),
                                  onLongPress: () => _showContextMenu(item),
                                );
                              },
                            ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showImportFilePicker(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _handleFileTap(FileItem item) {
    if (item.isDirectory) {
      context.push('/files/folder?path=${Uri.encodeComponent(item.path)}');
    } else {
      _openFile(item.path, item.name, item.type);
    }
  }

  void _openFile(String path, String name, FileType type) {
    final fileItem = FileItem(
      name: name,
      path: path,
      size: 0,
      isDirectory: false,
      modified: DateTime.now(),
      type: type,
      extension: FileHelpers.getFileExtension(path),
    );
    ref.read(recentsProvider.notifier).addRecent(fileItem);

    if (type == FileType.pdf) {
      context.push('/pdf?path=${Uri.encodeComponent(path)}&name=${Uri.encodeComponent(name)}');
    }
  }

  void _showImportFilePicker() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Import file feature coming soon')),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
