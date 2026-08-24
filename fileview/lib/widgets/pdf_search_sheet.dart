import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import '../theme/app_theme.dart';

class SearchResult {
  final int pageNumber;
  final String text;
  final Rect? rect;

  SearchResult({
    required this.pageNumber,
    required this.text,
    this.rect,
  });
}

class PdfSearchSheet extends StatefulWidget {
  final PdfViewerController controller;
  final VoidCallback onClose;

  const PdfSearchSheet({
    super.key,
    required this.controller,
    required this.onClose,
  });

  @override
  State<PdfSearchSheet> createState() => _PdfSearchSheetState();
}

class _PdfSearchSheetState extends State<PdfSearchSheet> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  PdfTextSearchResult? _searchResult;
  bool _isSearching = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _searchResult?.clear();
    super.dispose();
  }

  Future<void> _performSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isSearching = true;
      _errorMessage = null;
    });

    try {
      // In version 26, searchText is on the controller
      _searchResult = widget.controller.searchText(query);
      
      _searchResult?.addListener(() {
        if (mounted) {
          setState(() {
            _isSearching = false;
          });
        }
      });
    } catch (e) {
      setState(() {
        _isSearching = false;
        _errorMessage = 'Search failed: $e';
      });
    }
  }

  void _nextResult() {
    _searchResult?.nextInstance();
    setState(() {});
  }

  void _previousResult() {
    _searchResult?.previousInstance();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.pureBlack : AppTheme.pureWhite;
    final textColor = isDark ? AppTheme.pureWhite : AppTheme.pureBlack;

    return Container(
      color: bgColor,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(top: 8, bottom: 16),
              decoration: BoxDecoration(
                color: AppTheme.greyAccent.withOpacity(0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Search Field
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                focusNode: _focusNode,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'Search in document...',
                  hintStyle: const TextStyle(color: AppTheme.greyAccent),
                  prefixIcon: Icon(Icons.search, color: textColor),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: textColor),
                          onPressed: () {
                            _searchController.clear();
                            _searchResult?.clear();
                            setState(() {
                              _searchResult = null;
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: isDark ? AppTheme.pureWhite : AppTheme.pureBlack,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: (isDark ? AppTheme.pureWhite : AppTheme.pureBlack).withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: isDark ? AppTheme.pureWhite : AppTheme.pureBlack,
                    ),
                  ),
                  filled: true,
                  fillColor: isDark ? AppTheme.pureBlack : AppTheme.pureWhite,
                ),
                onSubmitted: (_) => _performSearch(),
              ),
            ),
            const SizedBox(height: 12),
            // Results Count & Navigation
            if (_searchResult != null && _searchResult!.totalInstanceCount > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_searchResult!.currentInstanceIndex} of ${_searchResult!.totalInstanceCount}',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_upward, color: textColor),
                          onPressed: _previousResult,
                        ),
                        IconButton(
                          icon: Icon(Icons.arrow_downward, color: textColor),
                          onPressed: _nextResult,
                        ),
                      ],
                    ),
                  ],
                ),
              )
            else if (_searchController.text.isNotEmpty && !_isSearching)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'No results found',
                  style: TextStyle(
                    color: AppTheme.greyAccent,
                    fontSize: 14,
                  ),
                ),
              ),
            if (_isSearching)
              const Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(
                  color: AppTheme.pureBlack,
                ),
              ),
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: AppTheme.redPdf,
                    fontSize: 14,
                  ),
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
