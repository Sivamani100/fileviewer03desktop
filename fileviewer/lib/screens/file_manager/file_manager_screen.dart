import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/file_types.dart';
import '../../core/utils/file_helpers.dart';
import '../../core/utils/formatters.dart';
import '../../models/file_item.dart';
import '../../models/recent_file.dart';
import '../../providers/file_system_provider.dart';
import '../../providers/recents_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/file_list_tile.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/storage_bar.dart';
import '../../widgets/quick_access_card.dart';

class FileManagerScreen extends ConsumerStatefulWidget {
  const FileManagerScreen({super.key});

  @override
  ConsumerState<FileManagerScreen> createState() => _FileManagerScreenState();
}

class _FileManagerScreenState extends ConsumerState<FileManagerScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(fileSystemProvider.notifier).loadDirectory('/storage/emulated/0');
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final fileState = ref.watch(fileSystemProvider);
    final recents = ref.watch(recentsProvider);
    final settings = ref.watch(settingsProvider);
    final isGrid = settings.defaultView == ViewMode.grid;

    final filteredItems = _isSearching && _searchController.text.isNotEmpty
        ? fileState.items.where((item) => 
            item.name.toLowerCase().contains(_searchController.text.toLowerCase()))
            .toList()
        : fileState.items;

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
            : const Text(AppStrings.appName),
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
      body: RefreshIndicator(
        onRefresh: () => ref.read(fileSystemProvider.notifier).refresh(),
        child: CustomScrollView(
          slivers: [
            // Storage Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: StorageBar(
                  onTap: () => context.push('/files/folder?path=/storage/emulated/0'),
                ),
              ),
            ),

            // Quick Access
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      AppStrings.quickAccess,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 100,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        QuickAccessCard(
                          icon: Icons.download,
                          color: Colors.blue,
                          label: AppStrings.downloads,
                          onTap: () => context.push('/files/folder?path=/storage/emulated/0/Download'),
                        ),
                        QuickAccessCard(
                          icon: Icons.description,
                          color: Colors.orange,
                          label: AppStrings.documents,
                          onTap: () => context.push('/files/folder?path=/storage/emulated/0/Documents'),
                        ),
                        QuickAccessCard(
                          icon: Icons.picture_as_pdf,
                          color: Colors.red,
                          label: 'PDFs',
                          onTap: () => context.push('/files/folder?path=/storage/emulated/0'),
                        ),
                        QuickAccessCard(
                          icon: Icons.image,
                          color: Colors.purple,
                          label: AppStrings.images,
                          onTap: () => context.push('/files/folder?path=/storage/emulated/0/DCIM'),
                        ),
                        QuickAccessCard(
                          icon: Icons.video_library,
                          color: Colors.teal,
                          label: AppStrings.videos,
                          onTap: () => context.push('/files/folder?path=/storage/emulated/0/Movies'),
                        ),
                        QuickAccessCard(
                          icon: Icons.music_note,
                          color: Colors.amber,
                          label: AppStrings.audio,
                          onTap: () => context.push('/files/folder?path=/storage/emulated/0/Music'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Recent Files Section
            if (recents.isNotEmpty && !_isSearching) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppStrings.recentFiles,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push('/recents'),
                        child: const Text(AppStrings.seeAll),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: recents.take(10).length,
                    itemBuilder: (context, index) {
                      final recent = recents[index];
                      return _buildRecentChip(recent);
                    },
                  ),
                ),
              ),
            ],

            // Main File List Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Internal Storage',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      Formatters.formatFileCount(filteredItems.length),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // File List
            if (fileState.isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filteredItems.isEmpty)
              const SliverFillRemaining(
                child: EmptyState(
                  icon: Icons.folder_open,
                  title: AppStrings.emptyFolder,
                  subtitle: AppStrings.emptyFolderSubtitle,
                ),
              )
            else if (isGrid)
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.8,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = filteredItems[index];
                      return _buildGridItem(item);
                    },
                    childCount: filteredItems.length,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = filteredItems[index];
                      return FileListTile(
                        fileItem: item,
                        onTap: () => _handleFileTap(item),
                      );
                    },
                    childCount: filteredItems.length,
                  ),
                ),
              ),

            const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showImportFilePicker(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildRecentChip(RecentFile recent) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 12),
      child: Card(
        child: InkWell(
          onTap: () => _openFile(recent.path, recent.name, recent.type),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: FileHelpers.getFileColor(recent.type).withOpacity(0.12),
                  child: Icon(
                    FileHelpers.getFileIcon(recent.type),
                    color: FileHelpers.getFileColor(recent.type),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        recent.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        Formatters.formatRelativeTime(recent.openedDateTime),
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGridItem(FileItem item) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _handleFileTap(item),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              FileHelpers.getFileIcon(item.type),
              size: 48,
              color: FileHelpers.getFileColor(item.type),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              item.isDirectory 
                  ? Formatters.formatFolderCount(item.size)
                  : FileHelpers.formatFileSize(item.size),
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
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
    // Add to recents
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
    // File picker implementation would go here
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
