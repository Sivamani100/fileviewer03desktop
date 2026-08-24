import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:ui';
import '../services/bookmark_service.dart';
import '../theme/app_theme.dart';
import '../widgets/pdf_search_sheet.dart';
import '../widgets/file_info_sheet.dart';
import '../widgets/viewer_settings_sheet.dart';
import 'page_thumbnails_screen.dart';
import 'ai_chat_screen.dart';

class ViewerScreen extends StatefulWidget {
  final String filePath;
  final String fileName;
  final int? initialPage;

  const ViewerScreen({
    super.key,
    required this.filePath,
    required this.fileName,
    this.initialPage,
  });

  @override
  State<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> with SingleTickerProviderStateMixin {
  // Overlay entry for the custom text‑selection toolbar
  OverlayEntry? _overlayEntry;
  final PdfViewerController _pdfViewerController = PdfViewerController();
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey<SfPdfViewerState>();
  
  bool _isLoading = true;
  bool _showControls = true;
  bool _isNightMode = false;
  bool _isSinglePage = false;
  int _currentPage = 1;
  int _totalPages = 0;
  bool _isBookmarked = false;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
    _updateStatusBar();
    _checkBookmarkStatus();
  }

  void _updateStatusBar() {
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: _isNightMode ? Brightness.light : Brightness.dark,
        statusBarBrightness: _isNightMode ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness: _isNightMode ? Brightness.light : Brightness.dark,
      ));
    // Ensure status bar is visible with appropriate overlays
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom]);
  }

  Future<void> _checkBookmarkStatus() async {
    final isBookmarked = await BookmarkService.isPageBookmarked(
      widget.filePath,
      _currentPage,
    );
    if (mounted) {
      setState(() => _isBookmarked = isBookmarked);
    }
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
      if (_showControls) {
        _animationController.forward();
      } else {
        _animationController.reverse();
        _hideAnnotationToolbar();
      }
    });
  }

  void _toggleNightMode() {
    setState(() {
      _isNightMode = !_isNightMode;
      _updateStatusBar();
    });
  }

  void _toggleScrollDirection() {
    setState(() {
      _isSinglePage = !_isSinglePage;
    });
  }

  Future<void> _toggleBookmark() async {
    await BookmarkService.toggleBookmark(
      widget.fileName,
      widget.filePath,
      _currentPage,
    );
    await _checkBookmarkStatus();
  }

  void _hideAnnotationToolbar() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pdfViewerController.dispose();
    _hideAnnotationToolbar();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = _isNightMode ? const Color(0xFF121212) : Colors.white;
    final textColor = _isNightMode ? Colors.white : Colors.black;
    final surfaceColor = _isNightMode ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // PDF Viewer
          GestureDetector(
            onTap: _toggleControls,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: EdgeInsets.only(top: _showControls ? 85 : 0),
              child: ColorFiltered(
                colorFilter: _isNightMode
                    ? const ColorFilter.matrix([
                        -1, 0, 0, 0, 255,
                        0, -1, 0, 0, 255,
                        0, -1, 0, 0, 255,
                        0, 0, 0, 1, 0,
                      ])
                    : const ColorFilter.matrix([
                        1, 0, 0, 0, 0,
                        0, 1, 0, 0, 0,
                        0, 0, 1, 0, 0,
                        0, 0, 0, 1, 0,
                      ]),
                child: SfPdfViewer.file(
                  File(widget.filePath),
                  key: _pdfViewerKey,
                  controller: _pdfViewerController,
                  pageLayoutMode: _isSinglePage ? PdfPageLayoutMode.single : PdfPageLayoutMode.continuous,
                  scrollDirection: _isSinglePage ? PdfScrollDirection.horizontal : PdfScrollDirection.vertical,
                  enableTextSelection: true,
                  canShowTextSelectionMenu: true,
                  onDocumentLoaded: (details) {
                    setState(() {
                      _isLoading = false;
                      _totalPages = _pdfViewerController.pageCount;
                    });
                    if (widget.initialPage != null) {
                      _pdfViewerController.jumpToPage(widget.initialPage!);
                    }
                  },
                  onPageChanged: (details) {
                    setState(() => _currentPage = details.newPageNumber);
                    _checkBookmarkStatus();
                  },
                  onTextSelectionChanged: (details) {
                    if (details.selectedText != null) {
                      _showAnnotationToolbar(details);
                    } else {
                      _hideAnnotationToolbar();
                    }
                  },
                ),
              ),
            ),
          ),
          
          // Custom Top App Bar
          FadeTransition(
            opacity: _fadeAnimation,
            child: IgnorePointer(
              ignoring: !_showControls,
              child: _buildTopBar(surfaceColor, textColor),
            ),
          ),

          // Compact Bottom Controls
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: IgnorePointer(
                ignoring: !_showControls,
                child: _buildBottomControls(surfaceColor, textColor),
              ),
            ),
          ),

          // Loading Indicator
          if (_isLoading)
            Container(
              color: bgColor,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }

  Widget _buildTopBar(Color surfaceColor, Color textColor) {
    return Column(
      children: [
        ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.lightRed.withOpacity(0.95),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.only(top: 5), 
              child: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                toolbarHeight: 56,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back_ios_new_rounded, color: AppTheme.pureWhite, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  widget.fileName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.pureWhite,
                    fontSize: 16,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                actions: [
                  IconButton(
                    icon: Icon(Icons.grid_view_rounded, color: AppTheme.pureWhite, size: 20),
                    tooltip: 'All Pages',
                    onPressed: _showPageThumbnails,
                  ),
                  IconButton(
                    icon: Icon(Icons.search_rounded, color: AppTheme.pureWhite, size: 22),
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => PdfSearchSheet(
                          controller: _pdfViewerController,
                          onClose: () => Navigator.pop(context),
                        ),
                      );
                    },
                  ),
                  _buildMoreMenu(AppTheme.pureWhite, surfaceColor),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showPageThumbnails() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PageThumbnailsScreen(
          filePath: widget.filePath,
          totalPages: _totalPages,
          onPageTap: (page) {
            _pdfViewerController.jumpToPage(page);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  void _showFileInfo() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => FileInfoSheet(
        filePath: widget.filePath,
        fileName: widget.fileName,
      ),
    );
  }

  void _showViewerSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => ViewerSettingsSheet(
        isNightMode: _isNightMode,
        isSinglePage: _isSinglePage,
        onNightModeToggle: _toggleNightMode,
        onLayoutToggle: _toggleScrollDirection,
      ),
    );
  }

  Widget _buildMoreMenu(Color textColor, Color surfaceColor) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert_rounded, color: textColor),
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onSelected: (value) {
        if (value == 'night') _toggleNightMode();
        if (value == 'layout') _toggleScrollDirection();
        if (value == 'share') Share.shareXFiles([XFile(widget.filePath)]);
        if (value == 'info') _showFileInfo();
        if (value == 'settings') _showViewerSettings();
        if (value == 'bookmark') _toggleBookmark();
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'bookmark',
          child: Row(
            children: [
              Icon(_isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded, size: 20, color: _isBookmarked ? AppTheme.redPdf : null),
              const SizedBox(width: 12),
              Text(_isBookmarked ? 'Remove Bookmark' : 'Add Bookmark'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'info',
          child: const Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 20),
              const SizedBox(width: 12),
              Text('File Info'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'settings',
          child: const Row(
            children: [
              Icon(Icons.tune_rounded, size: 20),
              const SizedBox(width: 12),
              Text('Reader Settings'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'night',
          child: Row(
            children: [
              Icon(_isNightMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded, size: 20),
              const SizedBox(width: 12),
              Text(_isNightMode ? 'Day Mode' : 'Night Mode'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'layout',
          child: Row(
            children: [
              Icon(_isSinglePage ? Icons.unfold_more_rounded : Icons.view_carousel_rounded, size: 20),
              const SizedBox(width: 12),
              Text(_isSinglePage ? 'Vertical Scroll' : 'Horizontal View'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'share',
          child: const Row(
            children: [
              Icon(Icons.share_rounded, size: 20),
              const SizedBox(width: 12),
              Text('Share PDF'),
            ],
          ),
        ),
      ],
    );
  }

  void _showAnnotationToolbar(PdfTextSelectionChangedDetails details) {
    _hideAnnotationToolbar();
    
    final OverlayState overlayState = Overlay.of(context);
    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: details.globalSelectedRegion!.top - 60,
        left: details.globalSelectedRegion!.left,
        child: Material(
          elevation: 4,
          borderRadius: BorderRadius.circular(24),
          color: const Color(0xFF2D2D2D),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildToolbarButton('Copy', () {
                  Clipboard.setData(ClipboardData(text: details.selectedText!));
                  _hideAnnotationToolbar();
                }),
                _buildToolbarDivider(),
                _buildToolbarButton('Highlight', () {
                  _hideAnnotationToolbar();
                }),
              ],
            ),
          ),
        ),
      ),
    );

    overlayState.insert(_overlayEntry!);
  }

  Widget _buildToolbarButton(String label, VoidCallback onPressed) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildToolbarDivider() {
    return Container(
      height: 16,
      width: 1,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: Colors.white24,
    );
  }

    Widget _buildBottomControls(Color surfaceColor, Color textColor) {
      return Container(
          height: 55,
          margin: const EdgeInsets.fromLTRB(35, 0, 35, 0),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppTheme.lightRed.withOpacity(0.95),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Page counter
            Text(
              '$_currentPage / $_totalPages',
              style: TextStyle(
                color: AppTheme.pureWhite.withOpacity(0.9),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 8),
            // Page adjusting slider
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppTheme.redPdf,
                  inactiveTrackColor: textColor.withOpacity(0.1),
                  thumbColor: AppTheme.redPdf,
                  overlayColor: AppTheme.redPdf.withOpacity(0.2),
                  trackHeight: 2,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                ),
                child: Slider(
                  value: _currentPage.toDouble(),
                  min: 1,
                  max: _totalPages.toDouble() > 0 ? _totalPages.toDouble() : 1,
                  onChanged: (v) {
                    _pdfViewerController.jumpToPage(v.toInt());
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            // AI Button — far right side
            IconButton(
              icon: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Colors.purple, Colors.blue, Colors.teal],
                ).createShader(bounds),
                child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AiChatScreen(pdfPath: widget.filePath),
                  ),
                );
              },
            ),
          ],
        ),
      );
    } 
  }
