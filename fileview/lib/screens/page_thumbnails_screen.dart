import 'dart:io';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../theme/app_theme.dart';

class PageThumbnailsScreen extends StatelessWidget {
  final String filePath;
  final int totalPages;
  final Function(int) onPageTap;

  const PageThumbnailsScreen({
    super.key,
    required this.filePath,
    required this.totalPages,
    required this.onPageTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('All Pages'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4, // 4 pages per row
          childAspectRatio: 0.65,
          crossAxisSpacing: 10,
          mainAxisSpacing: 14,
        ),
        itemCount: totalPages,
        itemBuilder: (context, index) {
          final pageNumber = index + 1;
          return Column(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => onPageTap(pageNumber),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        // Renders ACTUAL data from the PDF
                        AbsorbPointer(
                          child: SfPdfViewer.file(
                            File(filePath),
                            initialPageNumber: pageNumber,
                            canShowPaginationDialog: false,
                            canShowScrollHead: false,
                            enableDoubleTapZooming: false,
                            enableTextSelection: false,
                          ),
                        ),
                        // Page Number Badge
                        Positioned(
                          top: 4,
                          left: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.pureBlack.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '$pageNumber',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Page $pageNumber',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 9,
                      color: AppTheme.greyAccent,
                    ),
              ),
            ],
          );
        },
      ),
    );
  }
}
