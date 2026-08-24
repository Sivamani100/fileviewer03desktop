import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../app/app_state.dart';
import '../data/recent_pdf.dart';
import '../data/recent_pdfs_store.dart';
import '../utils/iterable_ext.dart';

class PdfViewerScreen extends StatefulWidget {
  final String pdfId;

  const PdfViewerScreen({super.key, required this.pdfId});

  @override
  State<PdfViewerScreen> createState() => _PdfViewerScreenState();
}

class _PdfViewerScreenState extends State<PdfViewerScreen> {
  final _viewerKey = GlobalKey<SfPdfViewerState>();
  final _controller = PdfViewerController();

  final _searchController = TextEditingController();
  PdfTextSearchResult? _searchResult;
  bool _searchOpen = false;

  int _pageNumber = 1;
  int _pageCount = 0;

  @override
  void dispose() {
    _searchController.dispose();
    _searchResult?.removeListener(_onSearchUpdated);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStateScope.of(context).store;
    final pdf = store.getAllSorted().where((e) => e.id == widget.pdfId).cast<RecentPdf?>().firstOrNull;

    if (pdf == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Document')),
        body: const Center(child: Text('Document not found.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          pdf.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () => setState(() => _searchOpen = !_searchOpen),
          ),
          IconButton(
            icon: const Icon(Icons.view_agenda_rounded),
            onPressed: () => _onMenuAction(store, pdf, _PdfMenuAction.goToPage),
          ),
          IconButton(
            icon: const Icon(Icons.bookmarks_rounded),
            onPressed: () => _viewerKey.currentState?.openBookmarkView(),
          ),
          IconButton(
            icon: Icon(pdf.isFavorite ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
            onPressed: () async {
              await store.toggleFavorite(pdf.id);
              if (mounted) setState(() {});
            },
          ),
          PopupMenuButton<_PdfMenuAction>(
            onSelected: (action) => _onMenuAction(store, pdf, action),
            itemBuilder: (context) {
              return const [
                PopupMenuItem(
                  value: _PdfMenuAction.share,
                  child: Text('Share'),
                ),
                PopupMenuItem(
                  value: _PdfMenuAction.goToPage,
                  child: Text('Go to page'),
                ),
                PopupMenuItem(
                  value: _PdfMenuAction.delete,
                  child: Text('Delete'),
                ),
              ];
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          SfPdfViewer.file(
            File(pdf.path),
            key: _viewerKey,
            controller: _controller,
            canShowPaginationDialog: true,
            enableTextSelection: true,
            onDocumentLoaded: (details) {
              setState(() {
                _pageCount = details.document.pages.count;
                _pageNumber = _controller.pageNumber;
              });
              store.upsert(
                pdf.copyWith(lastOpenedAtMillis: DateTime.now().millisecondsSinceEpoch),
              );
            },
            onPageChanged: (details) {
              setState(() => _pageNumber = details.newPageNumber);
            },
            onDocumentLoadFailed: (details) async {
              await showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Unable to open PDF'),
                  content: Text(details.description),
                  actions: [
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
              if (mounted) Navigator.pop(context);
            },
          ),
          if (_searchOpen) _SearchBar(
            controller: _searchController,
            result: _searchResult,
            onClose: () {
              _searchResult?.removeListener(_onSearchUpdated);
              _searchResult?.clear();
              setState(() {
                _searchOpen = false;
                _searchResult = null;
              });
            },
            onSearch: (query) {
              _searchResult?.removeListener(_onSearchUpdated);
              final result = _controller.searchText(query);
              result.addListener(_onSearchUpdated);
              setState(() => _searchResult = result);
            },
            onNext: () => _searchResult?.nextInstance(),
            onPrev: () => _searchResult?.previousInstance(),
          ),
        ],
      ),
      bottomNavigationBar: _BottomBar(
        pageNumber: _pageNumber,
        pageCount: _pageCount,
        onPrev: _pageNumber > 1 ? () => _controller.previousPage() : null,
        onNext: _pageCount > 0 && _pageNumber < _pageCount ? () => _controller.nextPage() : null,
      ),
    );
  }

  void _onSearchUpdated() {
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _onMenuAction(RecentPdfsStore store, RecentPdf pdf, _PdfMenuAction action) async {
    switch (action) {
      case _PdfMenuAction.share:
        await Share.shareXFiles([XFile(pdf.path)], text: pdf.title);
        break;
      case _PdfMenuAction.goToPage:
        if (_pageCount <= 0) break;
        final page = await showDialog<int>(
          context: context,
          builder: (context) => _GoToPageDialog(
            current: _pageNumber,
            max: _pageCount,
          ),
        );
        if (page != null) _controller.jumpToPage(page);
        break;
      case _PdfMenuAction.delete:
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete PDF?'),
            content: Text('This will delete "${pdf.title}" from device storage.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
        if (confirmed == true) {
          await store.deleteFileAndRemove(pdf.id);
          if (mounted) Navigator.pop(context);
        }
        break;
    }
  }
}

enum _PdfMenuAction { share, goToPage, delete }

class _BottomBar extends StatelessWidget {
  final int pageNumber;
  final int pageCount;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  const _BottomBar({
    required this.pageNumber,
    required this.pageCount,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Row(
          children: [
            IconButton(
              onPressed: onPrev,
              icon: const Icon(Icons.chevron_left_rounded),
              tooltip: 'Previous',
            ),
            Expanded(
              child: Center(
                child: Text(
                  pageCount <= 0 ? '—' : '$pageNumber / $pageCount',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            IconButton(
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right_rounded),
              tooltip: 'Next',
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final PdfTextSearchResult? result;
  final VoidCallback onClose;
  final ValueChanged<String> onSearch;
  final VoidCallback onNext;
  final VoidCallback onPrev;

  const _SearchBar({
    required this.controller,
    required this.result,
    required this.onClose,
    required this.onSearch,
    required this.onNext,
    required this.onPrev,
  });

  @override
  Widget build(BuildContext context) {
    final r = result;
    final count = r?.totalInstanceCount ?? 0;
    final index = (r?.currentInstanceIndex ?? 0) + 1;

    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Material(
            elevation: 2,
            borderRadius: BorderRadius.circular(16),
            color: Theme.of(context).colorScheme.surface,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        hintText: 'Search in document',
                        isDense: true,
                        border: OutlineInputBorder(borderSide: BorderSide.none),
                      ),
                      textInputAction: TextInputAction.search,
                      onSubmitted: (value) => onSearch(value.trim()),
                    ),
                  ),
                  if (count > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text('$index/$count'),
                    ),
                  IconButton(
                    onPressed: count > 0 ? onPrev : null,
                    icon: const Icon(Icons.keyboard_arrow_up_rounded),
                  ),
                  IconButton(
                    onPressed: count > 0 ? onNext : null,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  ),
                  IconButton(
                    onPressed: onClose,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoToPageDialog extends StatefulWidget {
  final int current;
  final int max;

  const _GoToPageDialog({required this.current, required this.max});

  @override
  State<_GoToPageDialog> createState() => _GoToPageDialogState();
}

class _GoToPageDialogState extends State<_GoToPageDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.current.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Go to page'),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(hintText: '1 - ${widget.max}'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final raw = _controller.text.trim();
            final page = int.tryParse(raw);
            if (page == null || page < 1 || page > widget.max) return;
            Navigator.pop(context, page);
          },
          child: const Text('Go'),
        ),
      ],
    );
  }
}
