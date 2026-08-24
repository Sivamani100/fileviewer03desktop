import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

import '../app/app_state.dart';
import '../data/recent_pdf.dart';
import '../services/pdf_import_service.dart';
import 'pdf_viewer_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _importService = PdfImportService();
  final _date = DateFormat('dd MMM, hh:mm a');
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final items = appState.store.getAllSorted();

    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Reader'),
        actions: [
          IconButton(
            onPressed: appState.toggleTheme,
            icon: Icon(
              appState.themeMode == ThemeMode.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            tooltip: 'Theme',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => setState(() {}),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.picture_as_pdf_rounded,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Open a PDF',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Import from Files and start reading instantly',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      onPressed: _busy ? null : () => _pickAndOpen(appState),
                      child: _busy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Open'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _SectionHeader(
              title: 'Recent',
              trailing: items.isEmpty
                  ? null
                  : TextButton(
                      onPressed: () async {
                        await appState.store.clearAll();
                        if (mounted) setState(() {});
                      },
                      child: const Text('Clear'),
                    ),
            ),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 28),
                child: Column(
                  children: [
                    Icon(
                      Icons.folder_open_rounded,
                      size: 64,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No PDFs yet',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap Open to import your first PDF',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            else
              ...items.map(
                (pdf) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _PdfTile(
                    pdf: pdf,
                    subtitle: _date.format(
                      DateTime.fromMillisecondsSinceEpoch(pdf.lastOpenedAtMillis),
                    ),
                    onTap: () => _openPdf(appState, pdf),
                    onMore: () => _showMore(appState, pdf),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndOpen(AppState appState) async {
    setState(() => _busy = true);
    try {
      final imported = await _importService.pickAndImportPdf();
      if (imported == null) return;

      final id = p.basenameWithoutExtension(imported.localPath);
      final pdf = RecentPdf(
        id: id,
        title: imported.title.isEmpty ? 'Document' : imported.title,
        path: imported.localPath,
        lastOpenedAtMillis: DateTime.now().millisecondsSinceEpoch,
        isFavorite: false,
      );

      await appState.store.upsert(pdf);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PdfViewerScreen(pdfId: pdf.id),
        ),
      );
      if (mounted) setState(() {});
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openPdf(AppState appState, RecentPdf pdf) async {
    final file = File(pdf.path);
    if (!await file.exists()) {
      await appState.store.removeById(pdf.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File not found. Removed from list.')),
        );
        setState(() {});
      }
      return;
    }

    await appState.store.upsert(
      pdf.copyWith(lastOpenedAtMillis: DateTime.now().millisecondsSinceEpoch),
    );

    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PdfViewerScreen(pdfId: pdf.id)),
    );
    if (mounted) setState(() {});
  }

  Future<void> _showMore(AppState appState, RecentPdf pdf) async {
    final action = await showModalBottomSheet<_PdfAction>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(
                    pdf.isFavorite ? Icons.bookmark_remove_rounded : Icons.bookmark_add_rounded,
                  ),
                  title: Text(pdf.isFavorite ? 'Remove from Favorites' : 'Add to Favorites'),
                  onTap: () => Navigator.pop(
                    context,
                    pdf.isFavorite ? _PdfAction.unfavorite : _PdfAction.favorite,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded),
                  title: const Text('Delete from device'),
                  onTap: () => Navigator.pop(context, _PdfAction.delete),
                ),
                ListTile(
                  leading: const Icon(Icons.remove_circle_outline_rounded),
                  title: const Text('Remove from list'),
                  onTap: () => Navigator.pop(context, _PdfAction.remove),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) return;
    if (action == null) return;

    switch (action) {
      case _PdfAction.favorite:
      case _PdfAction.unfavorite:
        await appState.store.toggleFavorite(pdf.id);
        if (mounted) setState(() {});
        break;
      case _PdfAction.remove:
        await appState.store.removeById(pdf.id);
        if (mounted) setState(() {});
        break;
      case _PdfAction.delete:
        final navigator = Navigator.of(context);
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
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
            );
          },
        );
        if (confirmed == true) {
          await appState.store.deleteFileAndRemove(pdf.id);
          if (mounted) setState(() {});
        }
        break;
    }
  }
}

enum _PdfAction { favorite, unfavorite, remove, delete }

class _SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        trailing ?? const SizedBox.shrink(),
      ],
    );
  }
}

class _PdfTile extends StatelessWidget {
  final RecentPdf pdf;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback onMore;

  const _PdfTile({
    required this.pdf,
    required this.subtitle,
    required this.onTap,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.picture_as_pdf_rounded,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pdf.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onMore,
                icon: const Icon(Icons.more_vert_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
