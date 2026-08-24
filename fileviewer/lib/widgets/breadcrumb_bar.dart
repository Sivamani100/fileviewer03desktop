import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';

class BreadcrumbBar extends StatelessWidget {
  final String currentPath;
  final Function(String) onPathSelected;

  const BreadcrumbBar({
    super.key,
    required this.currentPath,
    required this.onPathSelected,
  });

  List<String> _getPathSegments() {
    final segments = path.split(currentPath);
    final result = <String>[];
    var builtPath = '';
    
    for (final segment in segments) {
      if (segment.isEmpty) continue;
      builtPath = path.join(builtPath, segment);
      result.add(builtPath);
    }
    
    return result;
  }

  String _getSegmentName(String segmentPath) {
    final name = path.basename(segmentPath);
    
    // Handle special cases
    if (segmentPath == '/storage/emulated/0') {
      return AppStrings.internalStorage;
    }
    if (name == '0' && segmentPath.contains('emulated')) {
      return AppStrings.internalStorage;
    }
    
    return name;
  }

  @override
  Widget build(BuildContext context) {
    final segments = _getPathSegments();
    
    if (segments.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).dividerColor,
          ),
        ),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: segments.length,
        itemBuilder: (context, index) {
          final segmentPath = segments[index];
          final segmentName = _getSegmentName(segmentPath);
          final isLast = index == segments.length - 1;

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (index > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: AppColors.textSecondary.withOpacity(0.5),
                  ),
                ),
              TextButton(
                onPressed: isLast ? null : () => onPathSelected(segmentPath),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  segmentName,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isLast ? FontWeight.w600 : FontWeight.w500,
                    color: isLast 
                        ? AppColors.primary 
                        : AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
