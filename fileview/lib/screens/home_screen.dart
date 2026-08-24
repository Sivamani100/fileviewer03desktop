import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as path;
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../models/recent_file.dart';
import '../services/recent_files_service.dart';
import '../services/scanner_service.dart';
import '../services/pdf_creator_service.dart';
import '../theme/app_theme.dart';
import 'pdf_editor_screen.dart';
import '../widgets/recent_file_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<RecentFile> _recentFiles = [];
  List<RecentFile> _filteredFiles = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRecentFiles();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _filteredFiles = _recentFiles
          .where((file) => file.fileName
              .toLowerCase()
              .contains(_searchController.text.toLowerCase()))
          .toList();
    });
  }

  Future<void> _loadRecentFiles() async {
    final files = await RecentFilesService.getRecentFiles();
    setState(() {
      _recentFiles = files;
      _filteredFiles = files;
      _isLoading = false;
    });
  }

  Future<void> _importPdf() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      final filePath = file.path;

      if (filePath == null) return;

      final fileObj = File(filePath);
      if (!await fileObj.exists()) return;

      final stat = await fileObj.stat();
      final recentFile = RecentFile(
        fileName: path.basename(filePath),
        filePath: filePath,
        fileSize: stat.size,
        lastOpenedAt: DateTime.now(),
      );

      await RecentFilesService.addRecentFile(recentFile);
      await _loadRecentFiles();

      if (mounted) {
        Navigator.pushNamed(
          context,
          '/viewer',
          arguments: {
            'filePath': filePath,
            'fileName': recentFile.fileName,
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.redPdf,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _openRecentFile(RecentFile file) async {
    final fileObj = File(file.filePath);
    if (!await fileObj.exists()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File not found'),
            backgroundColor: AppTheme.greyAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      await RecentFilesService.removeRecentFile(file.filePath);
      await _loadRecentFiles();
      return;
    }

    final updatedFile = RecentFile(
      fileName: file.fileName,
      filePath: file.filePath,
      fileSize: file.fileSize,
      lastOpenedAt: DateTime.now(),
    );
    await RecentFilesService.addRecentFile(updatedFile);

    if (mounted) {
      Navigator.pushNamed(
        context,
        '/viewer',
        arguments: {
          'filePath': file.filePath,
          'fileName': file.fileName,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSearchBar(),
                  const SizedBox(height: 24),
                  _buildQuickActions(),
                  const SizedBox(height: 32),
                  _buildStatsSection(),
                  const SizedBox(height: 32),
                  _buildRecentFilesHeader(),
                ],
              ),
            ),
          ),
          _buildRecentFilesList(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _importPdf,
        backgroundColor: AppTheme.pureBlack,
        foregroundColor: AppTheme.pureWhite,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Import PDF'),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      floating: true,
      pinned: true,
      expandedHeight: 120,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsetsDirectional.only(start: 24, bottom: 16),
        title: Text(
          'PureRead',
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
      ),
      actions: [
        IconButton(
          icon: ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Colors.purple, Colors.blue, Colors.teal],
            ).createShader(bounds),
            child: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
          ),
          onPressed: () {
            Navigator.pushNamed(context, '/ai_chat');
          },
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () {},
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search documents...',
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () => _searchController.clear(),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildActionItem(
              'Canvas',
              Icons.draw_rounded,
              Colors.orange,
              () async {
                final path = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PdfCanvasEditorScreen()),
                );
                if (path != null) _handleNewPdf(path);
              },
            ),
            const SizedBox(width: 12),
            _buildActionItem(
              'Scanner',
              Icons.document_scanner_rounded,
              Colors.purple,
              () async {
                final path = await ScannerService.scanDocument();
                if (path != null) _handleNewPdf(path);
              },
            ),
            const SizedBox(width: 12),
            _buildActionItem(
              'Editor',
              Icons.edit_note_rounded,
              Colors.teal,
              () async {
                final path = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PdfCanvasEditorScreen(isImageMode: false)),
                );
                if (path != null) _handleNewPdf(path);
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionItem(String label, IconData icon, Color color, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleNewPdf(String filePath) async {
    final fileObj = File(filePath);
    final stat = await fileObj.stat();
    final recentFile = RecentFile(
      fileName: path.basename(filePath),
      filePath: filePath,
      fileSize: stat.size,
      lastOpenedAt: DateTime.now(),
    );
    await RecentFilesService.addRecentFile(recentFile);
    await _loadRecentFiles();
    
    if (mounted) {
      Navigator.pushNamed(
        context,
        '/viewer',
        arguments: {'filePath': filePath, 'fileName': recentFile.fileName},
      );
    }
  }

  void _showTextToPdfDialog() {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Convert Text to PDF'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(hintText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: contentController,
              maxLines: 5,
              decoration: const InputDecoration(hintText: 'Content'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final path = await PdfCreatorService.createPdfFromText(
                titleController.text,
                contentController.text,
              );
              Navigator.pop(context);
              if (path != null) _handleNewPdf(path);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Row(
      children: [
        _buildStatCard(
          'All Files',
          '${_recentFiles.length}',
          Icons.description_outlined,
          AppTheme.premiumBlue,
        ),
        const SizedBox(width: 16),
        _buildStatCard(
          'Last Week',
          '${_recentFiles.where((f) => f.lastOpenedAt.isAfter(DateTime.now().subtract(const Duration(days: 7)))).length}',
          Icons.access_time_rounded,
          AppTheme.redPdf,
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.1), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: color,
                    height: 1,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color.withOpacity(0.7),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentFilesHeader() {
    return Row(
      children: [
        Text(
          _searchController.text.isEmpty ? 'Recent Documents' : 'Search Results',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const Spacer(),
        if (_recentFiles.isNotEmpty && _searchController.text.isEmpty)
          TextButton(
            onPressed: () async {
              await RecentFilesService.clearRecentFiles();
              await _loadRecentFiles();
            },
            child: const Text('Clear All'),
          ),
      ],
    );
  }

  Widget _buildRecentFilesList() {
    if (_isLoading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_filteredFiles.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.folder_open_rounded,
                size: 64,
                color: AppTheme.greyAccent.withOpacity(0.3),
              ),
              const SizedBox(height: 16),
              Text(
                'No documents found',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.greyAccent,
                    ),
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: AnimationLimiter(
        child: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final file = _filteredFiles[index];
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: RecentFileTile(
                      file: file,
                      onTap: () => _openRecentFile(file),
                      onDelete: () async {
                        await RecentFilesService.removeRecentFile(file.filePath);
                        await _loadRecentFiles();
                      },
                    ),
                  ),
                ),
              );
            },
            childCount: _filteredFiles.length,
          ),
        ),
      ),
    );
  }
}
