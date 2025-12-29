import 'dart:typed_data';
class PdfDownloadHelper {
  static Future<void> downloadPDF(
    Uint8List bytes,
    String fileName,
  ) async {
    throw UnsupportedError(
      'PDF download on mobile should use open_file package directly',
    );
  }
}