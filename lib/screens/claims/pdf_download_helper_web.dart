import 'dart:typed_data';
import 'dart:convert';
import 'dart:html' as html;
import '../../core/utils/app_logger.dart';
class PdfDownloadHelper {
  static Future<void> downloadPDF(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      final blob = html.Blob([bytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', fileName)
        ..target = '_blank';
      html.document.body?.append(anchor);
      anchor.click();
      anchor.remove();
      Future.delayed(const Duration(seconds: 1), () {
        html.Url.revokeObjectUrl(url);
      });
    } catch (e) {
      try {
        final base64 = base64Encode(bytes);
        final dataUrl = 'data:application/pdf;base64,$base64';
        html.window.open(dataUrl, '_blank');
      } catch (e2) {
        AppLogger.d('Error downloading PDF: $e2');
        rethrow;
      }
    }
  }
}