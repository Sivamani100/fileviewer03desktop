import 'dart:io';

import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../data/recent_pdf.dart';
import 'pdf_viewer_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  Widget build(BuildContext context) {
    final store = AppStateScope.of(context).store;
    final items = store.getFavorites();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 28),
              child: Column(
                children: [
                  Icon(
                    Icons.bookmark_border_rounded,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No favorites',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Add a PDF to Favorites from Home or while viewing',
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
                child: _FavoriteTile(
                  pdf: pdf,
                  onTap: () async {
                    final navigator = Navigator.of(context);
                    if (!await File(pdf.path).exists()) {
                      await store.removeById(pdf.id);
                      if (mounted) setState(() {});
                      return;
                    }
                    await navigator.push(
                      MaterialPageRoute(builder: (_) => PdfViewerScreen(pdfId: pdf.id)),
                    );
                    if (mounted) setState(() {});
                  },
                  onRemove: () async {
                    await store.toggleFavorite(pdf.id);
                    if (mounted) setState(() {});
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  final RecentPdf pdf;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _FavoriteTile({
    required this.pdf,
    required this.onTap,
    required this.onRemove,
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
                child: Text(
                  pdf.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.bookmark_remove_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
