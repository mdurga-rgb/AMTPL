import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:dio/dio.dart';
import '../../../core/utils/app_logger.dart';
class DownloadHelper {
  static Future<void> downloadFile(String content, String fileName) async {
    try {
      final bytes = utf8.encode(content);
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(bytes);
      await OpenFile.open(file.path);
    } catch (e) {
      AppLogger.d('Error downloading file: $e');
      rethrow;
    }
  }
  static Future<void> downloadBytes(Uint8List bytes, String fileName) async {
    try {
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(bytes);
      await OpenFile.open(file.path);
    } catch (e) {
      AppLogger.d('Error downloading bytes: $e');
      rethrow;
    }
  }
  static Future<void> downloadFromUrl(String url, String fileName) async {
    try {
      final dio = Dio();
      final response = await dio.get(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final fileData = Uint8List.fromList(response.data);
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/$fileName');
      await file.writeAsBytes(fileData);
      await OpenFile.open(file.path);
    } catch (e) {
      AppLogger.d('Error downloading from URL: $e');
      rethrow;
    }
  }
}