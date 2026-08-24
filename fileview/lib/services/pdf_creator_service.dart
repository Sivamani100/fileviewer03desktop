import 'dart:io';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;

class PdfCreatorService {
  static final ImagePicker _picker = ImagePicker();

  static Future<String?> createPdfFromImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage();
      if (images.isEmpty) return null;

      final pdf = pw.Document();

      for (var imageFile in images) {
        final image = pw.MemoryImage(
          File(imageFile.path).readAsBytesSync(),
        );

        pdf.addPage(
          pw.Page(
            build: (pw.Context context) {
              return pw.Center(
                child: pw.Image(image),
              );
            },
          ),
        );
      }

      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'PDF_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File(path.join(directory.path, fileName));
      await file.writeAsBytes(await pdf.save());

      return file.path;
    } catch (e) {
      print('PDF Creation Error: $e');
    }
    return null;
  }

  static Future<String?> createPdfFromText(String title, String content) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(title, style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 20),
                pw.Text(content),
              ],
            );
          },
        ),
      );

      final directory = await getApplicationDocumentsDirectory();
      final fileName = 'Text_${DateTime.now().millisecondsSinceEpoch}.pdf';
      final file = File(path.join(directory.path, fileName));
      await file.writeAsBytes(await pdf.save());

      return file.path;
    } catch (e) {
      print('PDF Text Error: $e');
    }
    return null;
  }
}
