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
import '../../providers/recents_provider.dart';
import '../../widgets/empty_state.dart';

class RecentsScreen extends ConsumerWidget {
  const RecentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recents = ref.watch(recentsProvider);
    final groupedRecents = ref.watch(recentsProvider.notifier).getRecentsGroupedByDate();

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.recents),
        actions: [
          if (recents.isNotEmpty)
            TextButton.icon(
              onPressed: () => _showClearConfirmation(context, ref),
              icon: const Icon(Icons.clear_all),
              label: const Text(AppStrings.clearAll),
            ),
        ],
      ),
      body: recents.isEmpty
          ? const EmptyState(
              icon: Icons.access_time,
              title: AppStrings.noRecentFiles,
              subtitle: 'Files you open will appear here',
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: groupedRecents.length,
              itemBuilder: (context, index) {
                final groupName = groupedRecents.keys.elementAt(index);
                final groupFiles = groupedRecents[groupName]!;
                
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                      child: Text(
                        groupName,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    ...groupFiles.map((recent) => _buildRecentItem(context, recent, ref)),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildRecentItem(BuildContext context, RecentFile recent, WidgetRef ref) {
    return Dismissible(
      key: Key(recent.path),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppColors.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        ref.read(recentsProvider.notifier).removeRecent(recent.path);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Removed from recents')),
        );
      },
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: FileHelpers.getFileColor(recent.type).withOpacity(0.12),
          child: Icon(
            FileHelpers.getFileIcon(recent.type),
            color: FileHelpers.getFileColor(recent.type),
            size: 20,
          ),
        ),
        title: Text(
          recent.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Row(
          children: [
            Text(FileHelpers.formatFileSize(recent.size)),
            const SizedBox(width: 8),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textSecondary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(Formatters.formatRelativeTime(recent.openedDateTime)),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () => _showContextMenu(context, recent, ref),
        ),
        onTap: () => _openFile(context, recent, ref),
      ),
    );
  }

  void _openFile(BuildContext context, RecentFile recent, WidgetRef ref) {
    // Update recents (move to top)
    final fileItem = FileItem(
      name: recent.name,
      path: recent.path,
      size: recent.size,
      isDirectory: false,
      modified: recent.openedDateTime,
      type: recent.type,
      extension: FileHelpers.getFileExtension(recent.path),
    );
    ref.read(recentsProvider.notifier).addRecent(fileItem);

    if (recent.type == FileType.pdf) {
      context.push('/pdf?path=${Uri.encodeComponent(recent.path)}&name=${Uri.encodeComponent(recent.name)}');
    }
  }

  void _showContextMenu(BuildContext context, RecentFile recent, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.open_in_new),
              title: const Text(AppStrings.open),
              onTap: () {
                Navigator.pop(context);
                _openFile(context, recent, ref);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Remove from Recents'),
              onTap: () {
                Navigator.pop(context);
                ref.read(recentsProvider.notifier).removeRecent(recent.path);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showClearConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Recents'),
        content: const Text('Are you sure you want to clear all recent files?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () {
              ref.read(recentsProvider.notifier).clearAll();
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text(AppStrings.clear),
          ),
        ],
      ),
    );
  }
}
