import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../core/utils/file_helpers.dart';
import '../models/file_item.dart';

class FileContextMenu extends StatelessWidget {
  final FileItem fileItem;
  final VoidCallback onOpen;
  final VoidCallback onShare;
  final VoidCallback onCopyPath;
  final VoidCallback onDetails;
  final VoidCallback onDelete;

  const FileContextMenu({
    super.key,
    required this.fileItem,
    required this.onOpen,
    required this.onShare,
    required this.onCopyPath,
    required this.onDetails,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header with file info
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: FileHelpers.getFileColor(fileItem.type).withOpacity(0.12),
                  child: Icon(
                    FileHelpers.getFileIcon(fileItem.type),
                    color: FileHelpers.getFileColor(fileItem.type),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileItem.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        FileHelpers.formatFileSize(fileItem.size),
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          
          // Action buttons
          ListTile(
            leading: const Icon(Icons.open_in_new),
            title: const Text(AppStrings.open),
            onTap: onOpen,
          ),
          ListTile(
            leading: const Icon(Icons.share),
            title: const Text(AppStrings.share),
            onTap: onShare,
          ),
          ListTile(
            leading: const Icon(Icons.copy),
            title: const Text(AppStrings.copyPath),
            onTap: onCopyPath,
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text(AppStrings.fileDetails),
            onTap: onDetails,
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: AppColors.error),
            title: const Text(
              AppStrings.delete,
              style: TextStyle(color: AppColors.error),
            ),
            onTap: onDelete,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
