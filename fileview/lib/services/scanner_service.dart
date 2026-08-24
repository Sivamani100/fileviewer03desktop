import 'dart:io';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ScannerService {
  static final DocumentScannerOptions _options = DocumentScannerOptions(
    documentFormat: DocumentFormat.pdf,
    mode: ScannerMode.full,
    isGalleryImport: true,
  );

  static final _documentScanner = DocumentScanner(options: _options);

  static Future<String?> scanDocument() async {
    try {
      final result = await _documentScanner.scanDocument();
      if (result.pdf != null) {
        final pdfPath = result.pdf!.uri;
        final directory = await getApplicationDocumentsDirectory();
        final fileName = 'Scan_${DateTime.now().millisecondsSinceEpoch}.pdf';
        final savedPath = path.join(directory.path, fileName);
        
        await File(pdfPath).copy(savedPath);
        return savedPath;
      }
    } catch (e) {
      print('Scanner Error: $e');
    }
    return null;
  }
}
