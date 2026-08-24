import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/pdf_document.dart';

class StorageService {
  static const String boxName = 'pdfDocuments';
  static const String settingsBoxName = 'appSettings';
  late Box<PDFDocument> _pdfBox;
  late Box<dynamic> _settingsBox;

  static final StorageService _instance = StorageService._internal();

  StorageService._internal();

  factory StorageService() {
    return _instance;
  }

  Future<void> initialize() async {
    await Hive.initFlutter();
    Hive.registerAdapter(PDFDocumentAdapter());
    _pdfBox = await Hive.openBox<PDFDocument>(boxName);
    _settingsBox = await Hive.openBox(settingsBoxName);
  }

  Future<void> addPDF(PDFDocument document) async {
    await _pdfBox.put(document.id, document);
  }

  Future<void> removePDF(String id) async {
    await _pdfBox.delete(id);
  }

  List<PDFDocument> getAllPDFs() {
    return _pdfBox.values.toList();
  }

  PDFDocument? getPDF(String id) {
    return _pdfBox.get(id);
  }

  Future<void> updatePDF(PDFDocument document) async {
    await _pdfBox.put(document.id, document);
  }

  Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  dynamic getSetting(String key, {dynamic defaultValue}) {
    return _settingsBox.get(key, defaultValue: defaultValue);
  }

  Future<void> clear() async {
    await _pdfBox.clear();
  }

  Box<PDFDocument> get pdfBox => _pdfBox;
}

class FileService {
  static const String pdfDirectory = 'PDFDocuments';

  static Future<Directory> getPDFDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final pdfDir = Directory('${directory.path}/$pdfDirectory');
    if (!await pdfDir.exists()) {
      await pdfDir.create(recursive: true);
    }
    return pdfDir;
  }

  static Future<PDFDocument?> importPDF(File file) async {
    try {
      final pdfDir = await getPDFDirectory();
      final fileName = file.path.split('/').last;
      final newPath = '${pdfDir.path}/$fileName';
      
      // Copy file to app directory
      final copiedFile = await file.copy(newPath);
      
      // Create PDF document record
      final document = PDFDocument(
        id: const Uuid().v4(),
        name: fileName.replaceAll('.pdf', ''),
        filePath: copiedFile.path,
        fileSize: await copiedFile.length(),
      );

      await StorageService().addPDF(document);
      return document;
    } catch (e) {
      debugPrint('Error importing PDF: $e');
      return null;
    }
  }

  static Future<List<File>> scanPDFsInDocuments() async {
    try {
      final documentsDir = await getApplicationDocumentsDirectory();
      final pdfDir = Directory('${documentsDir.path}/$pdfDirectory');
      
      if (!await pdfDir.exists()) {
        return [];
      }

      final files = pdfDir.listSync();
      return files
          .whereType<File>()
          .where((f) => f.path.toLowerCase().endsWith('.pdf'))
          .toList();
    } catch (e) {
      debugPrint('Error scanning PDFs: $e');
      return [];
    }
  }

  static Future<void> deletePDF(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error deleting PDF: $e');
    }
  }

  static Future<int> getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.length();
      }
    } catch (e) {
      debugPrint('Error getting file size: $e');
    }
    return 0;
  }
}

class ImageToPDFService {
  static Future<File?> convertImagesToPDF(List<File> imageFiles) async {
    try {
      // This would require image_to_pdf functionality
      // For now, we'll create a placeholder
      debugPrint('Converting ${imageFiles.length} images to PDF...');
      return null;
    } catch (e) {
      debugPrint('Error converting images to PDF: $e');
      return null;
    }
  }
}
