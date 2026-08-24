import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path/path.dart' as path;
import '../theme/app_theme.dart';

class PdfCanvasEditorScreen extends StatefulWidget {
  final bool isImageMode;
  const PdfCanvasEditorScreen({super.key, this.isImageMode = false});

  @override
  State<PdfCanvasEditorScreen> createState() => _PdfCanvasEditorScreenState();
}

class _PdfCanvasEditorScreenState extends State<PdfCanvasEditorScreen> {
  final List<EditorItem> _items = [];
  final ImagePicker _picker = ImagePicker();
  bool _isSaving = false;

  void _addText() {
    setState(() {
      _items.add(EditorItem(
        type: ItemType.text,
        content: 'Double tap to edit text',
        position: const Offset(100, 100),
      ));
    });
  }

  Future<void> _addImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _items.add(EditorItem(
          type: ItemType.image,
          content: image.path,
          position: const Offset(50, 50),
          size: const Size(200, 200),
        ));
      });
    }
  }

  void _removeItem(EditorItem item) {
    setState(() {
      _items.remove(item);
    });
  }

  Future<void> _saveAsPdf() async {
    setState(() => _isSaving = true);
    try {
      final pdf = pw.Document();
      
      // For now, we'll create a single page with all items
      // In a more advanced version, we could handle multiple pages
      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Stack(
              children: _items.map((item) {
                if (item.type == ItemType.text) {
                  return pw.Positioned(
                    left: item.position.dx,
                    top: item.position.dy,
                    child: pw.Text(item.content),
                  );
                } else {
                  return pw.Positioned(
                    left: item.position.dx,
                    top: item.position.dy,
                    child: pw.Image(
                      pw.MemoryImage(File(item.content).readAsBytesSync()),
                      width: item.size.width,
                      height: item.size.height,
                    ),
                  );
                }
              }).toList(),
            );
          },
        ),
      );

      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'Edited_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File(path.join(directory.path, fileName));
      await file.writeAsBytes(await pdf.save());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF saved successfully!')),
        );
        Navigator.pop(context, file.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save PDF: $e')),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Editor Canvas'),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            IconButton(
              icon: const Icon(Icons.save_rounded),
              onPressed: _items.isEmpty ? null : _saveAsPdf,
            ),
        ],
      ),
      body: Stack(
        children: [
          // Canvas Grid Background
          Positioned.fill(
            child: GridPaper(
              color: AppTheme.greyAccent.withOpacity(0.05),
              interval: 100,
              divisions: 2,
              subdivisions: 5,
            ),
          ),
          // Editor Items
          ..._items.map((item) => PositionedItem(
                item: item,
                onDelete: () => _removeItem(item),
                onUpdate: () => setState(() {}),
              )),
          
          if (_items.isEmpty)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit_note_rounded, size: 64, color: AppTheme.greyAccent.withOpacity(0.2)),
                  const SizedBox(height: 16),
                  Text(
                    'Canvas is empty',
                    style: TextStyle(color: AppTheme.greyAccent.withOpacity(0.5)),
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildToolButton(Icons.text_fields_rounded, 'Add Text', _addText),
              _buildToolButton(Icons.add_photo_alternate_rounded, 'Add Image', _addImage),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildToolButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppTheme.premiumBlue),
            Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

enum ItemType { text, image }

class EditorItem {
  final ItemType type;
  String content;
  Offset position;
  Size size;

  EditorItem({
    required this.type,
    required this.content,
    required this.position,
    this.size = const Size(150, 50),
  });
}

class PositionedItem extends StatelessWidget {
  final EditorItem item;
  final VoidCallback onDelete;
  final VoidCallback onUpdate;

  const PositionedItem({
    super.key,
    required this.item,
    required this.onDelete,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: item.position.dx,
      top: item.position.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          item.position += details.delta;
          onUpdate();
        },
        onDoubleTap: () {
          if (item.type == ItemType.text) {
            _showEditTextDialog(context);
          }
        },
        child: Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.premiumBlue.withOpacity(0.5)),
                color: Colors.white.withOpacity(0.1),
              ),
              child: item.type == ItemType.text
                  ? Text(
                      item.content,
                      style: const TextStyle(fontSize: 16, color: Colors.black),
                    )
                  : Image.file(
                      File(item.content),
                      width: item.size.width,
                      height: item.size.height,
                      fit: BoxFit.cover,
                    ),
            ),
            Positioned(
              top: -10,
              right: -10,
              child: IconButton(
                icon: const Icon(Icons.cancel_rounded, color: Colors.red, size: 20),
                onPressed: onDelete,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditTextDialog(BuildContext context) {
    final controller = TextEditingController(text: item.content);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Text'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              item.content = controller.text;
              onUpdate();
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}
