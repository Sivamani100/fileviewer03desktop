import 'package:flutter/material.dart';
import '../models/pdf_document.dart';
import '../utils/constants.dart';

class PDFEditingScreen extends StatefulWidget {
  final PDFDocument document;

  const PDFEditingScreen({Key? key, required this.document}) : super(key: key);

  @override
  State<PDFEditingScreen> createState() => _PDFEditingScreenState();
}

class _PDFEditingScreenState extends State<PDFEditingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.document.name),
        elevation: 0,
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit_text',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 18),
                    SizedBox(width: 8),
                    Text('Edit Text'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'annotate',
                child: Row(
                  children: [
                    Icon(Icons.draw, size: 18),
                    SizedBox(width: 8),
                    Text('Annotate'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'add_signature',
                child: Row(
                  children: [
                    Icon(Icons.edit_note, size: 18),
                    SizedBox(width: 8),
                    Text('Add Signature'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'merge',
                child: Row(
                  children: [
                    Icon(Icons.merge, size: 18),
                    SizedBox(width: 8),
                    Text('Merge PDFs'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'split',
                child: Row(
                  children: [
                    Icon(Icons.cut, size: 18),
                    SizedBox(width: 8),
                    Text('Split PDF'),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              _handleEditingOption(value);
            },
          ),
        ],
      ),
      body: _buildEditingContent(),
    );
  }

  Widget _buildEditingContent() {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Feature Cards
              _buildFeatureCard(
                icon: Icons.edit,
                title: 'Edit Text',
                description: 'Edit text in PDF pages',
                onTap: () => _handleEditingOption('edit_text'),
              ),
              const SizedBox(height: 12),
              _buildFeatureCard(
                icon: Icons.draw,
                title: 'Annotate',
                description: 'Draw and add annotations',
                onTap: () => _handleEditingOption('annotate'),
              ),
              const SizedBox(height: 12),
              _buildFeatureCard(
                icon: Icons.edit_note,
                title: 'Add Signature',
                description: 'Sign the document electronically',
                onTap: () => _handleEditingOption('add_signature'),
              ),
              const SizedBox(height: 12),
              _buildFeatureCard(
                icon: Icons.merge,
                title: 'Merge PDFs',
                description: 'Combine multiple PDFs',
                onTap: () => _handleEditingOption('merge'),
              ),
              const SizedBox(height: 12),
              _buildFeatureCard(
                icon: Icons.cut,
                title: 'Split PDF',
                description: 'Extract or remove pages',
                onTap: () => _handleEditingOption('split'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: AppConstants.primaryColor, size: 32),
        title: Text(title, style: AppStyles.bodyLarge),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  void _handleEditingOption(String option) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(option.replaceAll('_', ' ').toUpperCase()),
        content: Text(
          'This feature is currently in development.\n\nSupported features:\n• Edit text in PDF\n• Add annotations and drawings\n• Insert digital signatures\n• Merge multiple PDF files\n• Split and extract pages',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
