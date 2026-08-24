import 'package:flutter/material.dart';
import 'package:pdfx/pdfx.dart';
import 'package:share_plus/share_plus.dart';
import '../models/pdf_document.dart';
import '../services/file_service.dart';
import '../utils/constants.dart';

class PDFViewerScreen extends StatefulWidget {
  final PDFDocument document;

  const PDFViewerScreen({Key? key, required this.document}) : super(key: key);

  @override
  State<PDFViewerScreen> createState() => _PDFViewerScreenState();
}

class _PDFViewerScreenState extends State<PDFViewerScreen> {
  PdfControllerPinch? _pdfController;
  late PDFDocument _document;
  int _currentPage = 1;
  int _totalPages = 0;
  bool _isLoading = true;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _document = widget.document;
    _currentPage = _document.lastViewedPage > 0 ? _document.lastViewedPage : 1;
    _initializePDFAsync();
  }

  Future<void> _initializePDFAsync() async {
    await _initializePDF();
  }

  Future<void> _initializePDF() async {
    try {
      final pdfDocumentFuture = PdfDocument.openFile(_document.filePath);
      _pdfController = PdfControllerPinch(
        document: pdfDocumentFuture,
        initialPage: _currentPage,
      );
      
      final pdfDocument = await pdfDocumentFuture;
      
      if (mounted) {
        setState(() {
          _totalPages = pdfDocument.pagesCount;
          _document.pages = _totalPages;
          _isLoading = false;
        });
      }

      // Update last viewed page
      _document.lastViewedPage = _currentPage;
      await StorageService().updatePDF(_document);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error opening PDF: $e')),
        );
        Navigator.pop(context);
      }
    }
  }

  void _toggleBookmark() {
    _document.toggleBookmark(_currentPage);
    setState(() {});
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _document.isBookmarked(_currentPage)
                ? 'Page $_currentPage bookmarked'
                : 'Bookmark removed',
          ),
        ),
      );
    }
  }

  void _goToPage(int pageNumber) {
    if (pageNumber > 0 && pageNumber <= _totalPages && _pdfController != null) {
      setState(() {
        _currentPage = pageNumber;
        _document.lastViewedPage = pageNumber;
      });
      StorageService().updatePDF(_document);
      // Note: PdfViewPinch handles page changes through onPageChanged callback
    }
  }

  void _showPageSelector() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Go to Page'),
        content: TextField(
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: 'Enter page number (1-$_totalPages)',
          ),
          onSubmitted: (value) {
            final pageNum = int.tryParse(value);
            if (pageNum != null) {
              _goToPage(pageNum);
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _sharePDF() {
    Share.shareXFiles(
      [XFile(_document.filePath)],
      subject: _document.name,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _showControls
          ? AppBar(
              title: Text(_document.name),
              elevation: 0,
              actions: [
                IconButton(
                  icon: Icon(
                    _document.isBookmarked(_currentPage)
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                  ),
                  onPressed: _toggleBookmark,
                ),
                IconButton(
                  icon: const Icon(Icons.share),
                  onPressed: _sharePDF,
                ),
                IconButton(
                  icon: const Icon(Icons.more_vert),
                  onPressed: () => _showMoreOptions(),
                ),
              ],
            )
          : null,
      body: GestureDetector(
        onTap: () {
          setState(() => _showControls = !_showControls);
        },
        child: _isLoading || _pdfController == null
            ? const Center(child: CircularProgressIndicator())
            : Stack(
                children: [
                  PdfViewPinch(
                    controller: _pdfController!,
                    onDocumentLoaded: (document) {},
                    onPageChanged: (page) {
                      setState(() {
                        _currentPage = page;
                        _document.lastViewedPage = page;
                      });
                      StorageService().updatePDF(_document);
                    },
                  ),
                  // Bottom Controls
                  if (_showControls)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: _buildBottomControls(),
                    ),
                  // Page Indicator
                  if (_showControls)
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$_currentPage / $_totalPages',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Page Slider
          Slider(
            value: _currentPage.toDouble(),
            min: 1,
            max: _totalPages.toDouble(),
            onChanged: (value) {
              _goToPage(value.toInt());
            },
            activeColor: AppConstants.primaryColor,
            inactiveColor: Colors.grey[600],
          ),
          // Control Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.first_page, color: Colors.white),
                onPressed: () => _goToPage(1),
              ),
              IconButton(
                icon: const Icon(Icons.navigate_before, color: Colors.white),
                onPressed: () => _goToPage(_currentPage - 1),
              ),
              GestureDetector(
                onTap: _showPageSelector,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$_currentPage / $_totalPages',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.navigate_next, color: Colors.white),
                onPressed: () => _goToPage(_currentPage + 1),
              ),
              IconButton(
                icon: const Icon(Icons.last_page, color: Colors.white),
                onPressed: () => _goToPage(_totalPages),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.zoom_in),
              title: const Text('Zoom In'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.zoom_out),
              title: const Text('Zoom Out'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.bookmark),
              title: Text(
                _document.isBookmarked(_currentPage)
                    ? 'Remove Bookmark'
                    : 'Add Bookmark',
              ),
              onTap: () {
                _toggleBookmark();
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share'),
              onTap: () {
                _sharePDF();
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pdfController?.dispose();
    super.dispose();
  }
}
