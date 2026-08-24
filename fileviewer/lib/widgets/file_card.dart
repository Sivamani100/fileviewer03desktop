import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/file_helpers.dart';
import '../core/utils/formatters.dart';
import '../models/file_item.dart';

class FileCard extends StatelessWidget {
  final FileItem fileItem;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const FileCard({
    super.key,
    required this.fileItem,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Hero(
              tag: 'file_icon_${fileItem.path}',
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: FileHelpers.getFileColor(fileItem.type).withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  FileHelpers.getFileIcon(fileItem.type),
                  size: 32,
                  color: FileHelpers.getFileColor(fileItem.type),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                fileItem.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              fileItem.isDirectory
                  ? Formatters.formatFolderCount(fileItem.size)
                  : FileHelpers.formatFileSize(fileItem.size),
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              Formatters.formatDate(fileItem.modified),
              style: TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
