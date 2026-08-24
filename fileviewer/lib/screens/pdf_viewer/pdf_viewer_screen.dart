import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/file_helpers.dart';
import '../../core/utils/formatters.dart';
import '../../providers/bookmarks_provider.dart';

class PDFViewerScreen extends ConsumerStatefulWidget {
  final String filePath;
  final String fileName;
  final int startPage;

  const PDFViewerScreen({
    super.key,
    required this.filePath,
    required this.fileName,
    this.startPage = 1,
  });

  @override
  ConsumerState<PDFViewerScreen> createState() => _PDFViewerScreenState();
}

class _PDFViewerScreenState extends ConsumerState<PDFViewerScreen> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  final PdfViewerController _pdfViewerController = PdfViewerController();
  
  bool _showToolbars = true;
  bool _isLoading = true;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 0;
  bool _isNightMode = false;
  String? _password;
  
  Timer? _toolbarHideTimer;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _currentPage = widget.startPage;
  }

  @override
  void dispose() {
    _toolbarHideTimer?.cancel();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _resetToolbarTimer() {
    _toolbarHideTimer?.cancel();
    if (!_showToolbars) {
      setState(() => _showToolbars = true);
    }
    _toolbarHideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _showToolbars = false);
      }
    });
  }

  void _handleMenuAction(String value) {
    switch (value) {
      case 'bookmark':
        _addBookmark();
        break;
      case 'jump':
        _showJumpToPageDialog();
        break;
      case 'share':
        Share.shareXFiles([XFile(widget.filePath)], text: widget.fileName);
        break;
      case 'info':
        _showFileInfo();
        break;
      case 'night':
        setState(() => _isNightMode = !_isNightMode);
        break;
    }
    _resetToolbarTimer();
  }

  void _addBookmark() {
    ref.read(bookmarksProvider.notifier).addBookmark(
      widget.filePath,
      widget.fileName,
      _currentPage,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${AppStrings.bookmarkAdded} (Page $_currentPage)'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showJumpToPageDialog() {
    final textController = TextEditingController(text: _currentPage.toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.jumpToPage),
        content: TextField(
          controller: textController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: '1 - $_totalPages',
            border: const OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () {
              final page = int.tryParse(textController.text);
              if (page != null && page >= 1 && page <= _totalPages) {
                _pdfViewerController.jumpToPage(page);
                Navigator.pop(context);
              }
            },
            child: const Text(AppStrings.confirm),
          ),
        ],
      ),
    );
  }

  void _showFileInfo() {
    final file = File(widget.filePath);
    final stat = file.statSync();
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black87,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.picture_as_pdf, size: 48, color: AppColors.pdfColor),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.fileName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'PDF Document',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 32, color: Colors.white24),
            _buildInfoRow('Path', widget.filePath),
            _buildInfoRow('Size', FileHelpers.formatFileSize(stat.size)),
            _buildInfoRow('Pages', '$_totalPages'),
            _buildInfoRow('Current Page', '$_currentPage'),
            _buildInfoRow('Modified', Formatters.formatDateDetailed(stat.modified)),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPasswordDialog() {
    final textController = TextEditingController();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.enterPassword),
        content: TextField(
          controller: textController,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: AppStrings.passwordHint,
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop();
            },
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () {
              setState(() {
                _password = textController.text;
                _error = null;
                _isLoading = true;
              });
              Navigator.pop(context);
            },
            child: const Text(AppStrings.confirm),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBookmarked = ref.watch(bookmarksProvider.notifier).isBookmarked(widget.filePath, _currentPage);

    Widget pdfViewer = SfPdfViewer.file(
      File(widget.filePath),
      key: _pdfViewerKey,
      controller: _pdfViewerController,
      initialPageNumber: widget.startPage,
      password: _password,
      onDocumentLoaded: (details) {
        setState(() {
          _totalPages = details.document.pages.count;
          _isLoading = false;
        });
        _resetToolbarTimer();
      },
      onPageChanged: (details) {
        setState(() => _currentPage = details.newPageNumber);
      },
      onDocumentLoadFailed: (details) {
        if (details.description.contains('password') || 
            details.description.contains('Password')) {
          _showPasswordDialog();
        } else {
          setState(() {
            _error = details.description;
            _isLoading = false;
          });
        }
      },
    );

    if (_isNightMode) {
      pdfViewer = ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          -1, 0, 0, 0, 255,
          0, -1, 0, 0, 255,
          0, 0, -1, 0, 255,
          0, 0, 0, 1, 0,
        ]),
        child: pdfViewer,
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _resetToolbarTimer,
        child: Stack(
          children: [
            // PDF Viewer
            pdfViewer,

            // Loading State
            if (_isLoading)
              Container(
                color: Colors.black,
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 16),
                      Text(
                        AppStrings.loadingPdf,
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),

            // Error State
            if (_error != null)
              Container(
                color: Colors.black,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.white54),
                      const SizedBox(height: 16),
                      Text(
                        AppStrings.errorLoadingPdf,
                        style: const TextStyle(color: Colors.white, fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _error!,
                        style: TextStyle(color: Colors.white.withOpacity(0.7)),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: () {
                          setState(() {
                            _error = null;
                            _isLoading = true;
                          });
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),

            // Top Toolbar
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              top: _showToolbars ? 0 : -100,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black87,
                      Colors.black54,
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => context.pop(),
                        ),
                        Expanded(
                          child: Text(
                            widget.fileName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '$_currentPage / $_totalPages',
                            style: const TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert, color: Colors.white),
                          onSelected: _handleMenuAction,
                          color: Colors.grey[900],
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'bookmark',
                              child: Row(
                                children: [
                                  Icon(
                                    isBookmarked ? Icons.bookmark : Icons.bookmark_outline,
                                    color: isBookmarked ? AppColors.pdfColor : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(isBookmarked ? 'Bookmarked' : AppStrings.addBookmark),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'jump',
                              child: Row(
                                children: [
                                  Icon(Icons.navigation),
                                  SizedBox(width: 12),
                                  Text(AppStrings.jumpToPage),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'night',
                              child: Row(
                                children: [
                                  Icon(_isNightMode ? Icons.light_mode : Icons.dark_mode),
                                  const SizedBox(width: 12),
                                  Text(_isNightMode ? 'Light Mode' : 'Night Mode'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'share',
                              child: Row(
                                children: [
                                  Icon(Icons.share),
                                  SizedBox(width: 12),
                                  Text(AppStrings.share),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'info',
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline),
                                  SizedBox(width: 12),
                                  Text(AppStrings.fileInfo),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Toolbar
            AnimatedPositioned(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              bottom: _showToolbars ? 0 : -100,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black87,
                      Colors.black54,
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '$_currentPage',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Slider(
                            value: _currentPage.toDouble().clamp(1, _totalPages.toDouble()),
                            min: 1,
                            max: _totalPages.toDouble().clamp(1, double.infinity),
                            onChanged: (value) {
                              _pdfViewerController.jumpToPage(value.toInt());
                              _resetToolbarTimer();
                            },
                            activeColor: Colors.white,
                            inactiveColor: Colors.white24,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '$_totalPages',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
