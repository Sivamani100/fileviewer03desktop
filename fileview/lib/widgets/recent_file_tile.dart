import 'package:flutter/material.dart';
import '../models/recent_file.dart';
import '../theme/app_theme.dart';

class RecentFileTile extends StatelessWidget {
  final RecentFile file;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const RecentFileTile({
    super.key,
    required this.file,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Dismissible(
        key: Key(file.filePath),
        direction: DismissDirection.endToStart,
        background: Container(
          decoration: BoxDecoration(
            color: AppTheme.redPdf.withOpacity(0.8),
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 24),
          child: const Icon(
            Icons.delete_outline_rounded,
            color: AppTheme.pureWhite,
            size: 28,
          ),
        ),
        onDismissed: (_) => onDelete(),
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // PDF Icon Container
                    Hero(
                      tag: 'pdf_icon_${file.filePath}',
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: AppTheme.redPdf.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.picture_as_pdf_rounded,
                          color: AppTheme.redPdf,
                          size: 30,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // File Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            file.fileName,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${file.formattedSize} • ${file.formattedDate}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // More/Action button
                    IconButton(
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: AppTheme.greyAccent,
                        size: 20,
                      ),
                      onPressed: () {
                        // Could show a bottom sheet with Share, Info, etc.
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
