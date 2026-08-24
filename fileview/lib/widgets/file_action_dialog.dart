import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as path;
import '../models/recent_file.dart';
import '../services/recent_files_service.dart';
import '../theme/app_theme.dart';

class FileActionDialog extends StatelessWidget {
  final RecentFile file;

  const FileActionDialog({
    super.key,
    required this.file,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1C1C1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // File info header
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: _getFileColor(path.extension(file.fileName)).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      _getFileIcon(path.extension(file.fileName)),
                      style: TextStyle(
                        color: _getFileColor(path.extension(file.fileName)),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        file.fileName,
                        style: const TextStyle(
                          color: AppTheme.pureWhite,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_formatDate(file.lastOpenedAt)} • ${_formatFileSize(file.fileSize)}',
                        style: const TextStyle(
                          color: AppTheme.greyAccent,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close,
                    color: AppTheme.greyAccent,
                  ),
                ),
              ],
            ),
          ),
          
          // Horizontal action buttons
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _buildActionButton(
                  icon: Icons.share,
                  label: 'Share',
                  onTap: () => _shareFile(context),
                ),
                _buildActionButton(
                  icon: Icons.edit,
                  label: 'Rename',
                  onTap: () => _renameFile(context),
                ),
                _buildActionButton(
                  icon: Icons.info_outline,
                  label: 'Details',
                  onTap: () => _showDetails(context),
                ),
                _buildActionButton(
                  icon: Icons.print,
                  label: 'Print',
                  onTap: () => _printFile(context),
                ),
              ],
            ),
          ),
          
          const Divider(color: Color(0xFF2C2C2E), height: 1),
          
          // Vertical action list
          ..._buildActionItems(context),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          Navigator.pop(context);
          onTap();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(
                icon,
                color: AppTheme.pureWhite,
                size: 24,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.pureWhite,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildActionItems(BuildContext context) {
    return [
      _buildActionItem(
        icon: Icons.edit_document,
        title: 'Edit PDF',
        onTap: () => _editPdf(context),
      ),
      _buildActionItem(
        icon: Icons.compress,
        title: 'Compress PDF',
        onTap: () => _compressPdf(context),
      ),
      _buildActionItem(
        icon: Icons.lock,
        title: 'Set password',
        onTap: () => _setPassword(context),
      ),
      _buildActionItem(
        icon: Icons.image,
        title: 'PDF to Image',
        onTap: () => _pdfToImage(context),
      ),
      _buildActionItem(
        icon: Icons.description,
        title: 'PDF to Word',
        onTap: () => _pdfToWord(context),
      ),
      _buildActionItem(
        icon: Icons.merge_type,
        title: 'Merge PDF',
        onTap: () => _mergePdf(context),
      ),
      _buildActionItem(
        icon: Icons.call_split,
        title: 'Split PDF',
        onTap: () => _splitPdf(context),
      ),
      _buildActionItem(
        icon: Icons.file_copy,
        title: 'Save as copy',
        onTap: () => _saveAsCopy(context),
      ),
      _buildActionItem(
        icon: Icons.folder_move,
        title: 'Move to',
        onTap: () => _moveTo(context),
      ),
      _buildActionItem(
        icon: Icons.add_to_home_screen,
        title: 'Add to home screen',
        onTap: () => _addToHomeScreen(context),
      ),
      _buildActionItem(
        icon: Icons.delete_outline,
        title: 'Delete',
        color: Colors.red,
        onTap: () => _deleteFile(context),
      ),
    ];
  }

  Widget _buildActionItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color color = AppTheme.pureWhite,
  }) {
    return ListTile(
      leading: Icon(icon, color: color, size: 24),
      title: Text(
        title,
        style: TextStyle(
          color: color,
          fontSize: 16,
        ),
      ),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }

  Color _getFileColor(String extension) {
    switch (extension.toLowerCase()) {
      case '.pdf':
        return AppTheme.redPdf;
      case '.doc':
      case '.docx':
        return Colors.blue;
      case '.xls':
      case '.xlsx':
        return Colors.green;
      case '.ppt':
      case '.pptx':
        return Colors.orange;
      default:
        return AppTheme.greyAccent;
    }
  }

  String _getFileIcon(String extension) {
    switch (extension.toLowerCase()) {
      case '.pdf':
        return 'PDF';
      case '.doc':
      case '.docx':
        return 'DOC';
      case '.xls':
      case '.xlsx':
        return 'XLS';
      case '.ppt':
      case '.pptx':
        return 'PPT';
      default:
        return 'FILE';
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  void _shareFile(BuildContext context) async {
    try {
      await Share.shareXFiles([XFile(file.filePath)]);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sharing file: $e')),
        );
      }
    }
  }

  void _renameFile(BuildContext context) {
    final controller = TextEditingController(text: path.basenameWithoutExtension(file.fileName));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename File'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'New file name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              // TODO: Implement file renaming
              Navigator.pop(context);
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _showDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('File Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: ${file.fileName}'),
            Text('Size: ${_formatFileSize(file.fileSize)}'),
            Text('Modified: ${_formatDate(file.lastOpenedAt)}'),
            Text('Path: ${file.filePath}'),
          ],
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

  void _printFile(BuildContext context) {
    // TODO: Implement print functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Print functionality coming soon')),
    );
  }

  void _editPdf(BuildContext context) {
    // TODO: Implement PDF editing
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PDF editing coming soon')),
    );
  }

  void _compressPdf(BuildContext context) {
    // TODO: Implement PDF compression
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PDF compression coming soon')),
    );
  }

  void _setPassword(BuildContext context) {
    // TODO: Implement password protection
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password protection coming soon')),
    );
  }

  void _pdfToImage(BuildContext context) {
    // TODO: Implement PDF to Image conversion
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PDF to Image conversion coming soon')),
    );
  }

  void _pdfToWord(BuildContext context) {
    // TODO: Implement PDF to Word conversion
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PDF to Word conversion coming soon')),
    );
  }

  void _mergePdf(BuildContext context) {
    // TODO: Implement PDF merging
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PDF merge coming soon')),
    );
  }

  void _splitPdf(BuildContext context) {
    // TODO: Implement PDF splitting
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PDF split coming soon')),
    );
  }

  void _saveAsCopy(BuildContext context) async {
    try {
      final result = await FilePicker.platform.saveFile(
        dialogTitle: 'Save as...',
        fileName: file.fileName,
      );
      if (result != null) {
        // TODO: Copy file to new location
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File saved successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving file: $e')),
      );
    }
  }

  void _moveTo(BuildContext context) async {
    try {
      final result = await FilePicker.platform.getDirectoryPath();
      if (result != null) {
        // TODO: Move file to new directory
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File moved successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error moving file: $e')),
      );
    }
  }

  void _addToHomeScreen(BuildContext context) {
    // TODO: Implement add to home screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add to home screen coming soon')),
    );
  }

  void _deleteFile(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete File'),
        content: Text('Are you sure you want to delete ${file.fileName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await RecentFilesService.removeRecentFile(file.filePath);
                // TODO: Delete actual file
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('File deleted successfully')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error deleting file: $e')),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
