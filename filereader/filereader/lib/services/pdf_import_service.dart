import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class PdfImportResult {
  final String title;
  final String localPath;

  const PdfImportResult({required this.title, required this.localPath});
}

class PdfImportService {
  static const XTypeGroup _pdfGroup = XTypeGroup(
    label: 'PDF',
    extensions: <String>['pdf'],
  );

  Future<PdfImportResult?> pickAndImportPdf() async {
    final file = await openFile(acceptedTypeGroups: const <XTypeGroup>[_pdfGroup]);
    if (file == null) return null;

    final fileName = p.basename(file.path);
    final bytes = await file.readAsBytes();

    final appDir = await getApplicationDocumentsDirectory();
    final pdfDir = Directory(p.join(appDir.path, 'pdfs'));
    if (!await pdfDir.exists()) {
      await pdfDir.create(recursive: true);
    }

    final uniquePrefix = DateTime.now().microsecondsSinceEpoch.toString();
    final safeName = fileName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final localPath = p.join(pdfDir.path, '${uniquePrefix}_$safeName');

    final localFile = File(localPath);
    await localFile.writeAsBytes(bytes, flush: true);

    return PdfImportResult(title: p.basenameWithoutExtension(fileName), localPath: localPath);
  }
}

