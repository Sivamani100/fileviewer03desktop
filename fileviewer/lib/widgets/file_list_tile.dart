import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/file_helpers.dart';
import '../core/utils/formatters.dart';
import '../models/file_item.dart';

class FileListTile extends StatelessWidget {
  final FileItem fileItem;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const FileListTile({
    super.key,
    required this.fileItem,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Hero(
        tag: 'file_icon_${fileItem.path}',
        child: CircleAvatar(
          backgroundColor: FileHelpers.getFileColor(fileItem.type).withOpacity(0.12),
          child: Icon(
            FileHelpers.getFileIcon(fileItem.type),
            color: FileHelpers.getFileColor(fileItem.type),
            size: 22,
          ),
        ),
      ),
      title: Text(
        fileItem.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w500),
      ),
      subtitle: Row(
        children: [
          Text(
            fileItem.isDirectory
                ? Formatters.formatFolderCount(fileItem.size)
                : FileHelpers.formatFileSize(fileItem.size),
          ),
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
          Text(Formatters.formatDate(fileItem.modified)),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.more_vert, size: 20),
        onPressed: onLongPress,
      ),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}
