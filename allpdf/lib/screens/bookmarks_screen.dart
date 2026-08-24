import 'package:flutter/material.dart';
import '../models/pdf_document.dart';
import '../services/file_service.dart';
import '../utils/constants.dart';
import 'pdf_viewer_screen.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({Key? key}) : super(key: key);

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  late List<PDFDocument> _documents = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookmarkedDocuments();
  }

  Future<void> _loadBookmarkedDocuments() async {
    setState(() => _isLoading = true);
    try {
      final storage = StorageService();
      final allDocs = storage.getAllPDFs();
      final bookmarkedDocs =
          allDocs.where((doc) => doc.bookmarkedPages.isNotEmpty).toList();
      setState(() {
        _documents = bookmarkedDocs;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmarks'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _documents.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.bookmark_border,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No bookmarks yet',
                        style: AppStyles.bodyLarge.copyWith(
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(AppConstants.defaultPadding),
                  itemCount: _documents.length,
                  itemBuilder: (context, index) {
                    final doc = _documents[index];
                    return _buildDocumentBookmarks(doc);
                  },
                ),
    );
  }

  Widget _buildDocumentBookmarks(PDFDocument doc) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              doc.name,
              style: AppStyles.headingMedium,
            ),
          ),
          Divider(height: 1, indent: 16, endIndent: 16),
          ...doc.bookmarkedPages.map((pageNum) {
            return ListTile(
              leading: const Icon(Icons.bookmark, color: AppConstants.primaryColor),
              title: Text('Page $pageNum'),
              trailing: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () {
                  doc.toggleBookmark(pageNum);
                  _loadBookmarkedDocuments();
                },
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PDFViewerScreen(document: doc),
                  ),
                );
              },
            );
          }).toList(),
        ],
      ),
    );
  }
}
