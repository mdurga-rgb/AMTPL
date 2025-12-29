import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:easy_localization/easy_localization.dart';
import 'package:zstandard/zstandard.dart';
import '../../config/theme.dart';
import 'app_logger.dart';
class ImageCompressionUtils {
  static const int maxSizeBytes = 2 * 1024 * 1024;
  static const int maxWidth = 1920;
  static const int maxHeight = 1080;
  static const int jpegQuality = 75;
  static const int pdfCompressionLevel = 3;
  static Future<Uint8List> compressImageForBase64(
    Uint8List bytes, {
    String? fileName,
  }) async {
    try {
      if (bytes.length <= maxSizeBytes) {
        return bytes;
      }
      final decodedImage = img.decodeImage(bytes);
      if (decodedImage == null) {
        AppLogger.w(
          'Failed to decode image ${fileName ?? "unknown"}, using original',
        );
        return bytes;
      }
      img.Image resizedImage = decodedImage;
      if (decodedImage.width > maxWidth || decodedImage.height > maxHeight) {
        resizedImage = img.copyResize(
          decodedImage,
          width: decodedImage.width > maxWidth ? maxWidth : null,
          height: decodedImage.height > maxHeight ? maxHeight : null,
          maintainAspect: true,
        );
      }
      try {
        final jpegBytes = img.encodeJpg(resizedImage, quality: jpegQuality);
        if (jpegBytes.isNotEmpty) {
          final compressedBytes = Uint8List.fromList(jpegBytes);
          return compressedBytes;
        } else {
          AppLogger.w(
            'JPEG encoding returned empty for ${fileName ?? "unknown"}, using original',
          );
          return bytes;
        }
      } catch (encodeError) {
        AppLogger.w(
          'Error encoding JPEG for ${fileName ?? "unknown"}: $encodeError, using original',
        );
        return bytes;
      }
    } catch (e, stackTrace) {
      AppLogger.e(
        'Error compressing image ${fileName ?? "unknown"}',
        e,
        stackTrace,
      );
      return bytes;
    }
  }
  static Future<String?> compressAndEncodeToBase64(
    Uint8List bytes, {
    String? fileName,
  }) async {
    try {
      final compressedBytes = await compressImageForBase64(
        bytes,
        fileName: fileName,
      );
      return base64Encode(compressedBytes);
    } catch (e) {
      AppLogger.e(
        'Error in compressAndEncodeToBase64 for ${fileName ?? "unknown"}',
        e,
      );
      return null;
    }
  }
  static void showProcessingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => PopScope(
            canPop: false,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(
                      strokeWidth: 4,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Processing file...'.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Please wait...'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
    );
  }
  static void hideProcessingDialog(BuildContext context) {
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }
  static bool _isPdfFile(String? fileExtension, [Uint8List? bytes]) {
    if (fileExtension != null) {
      return fileExtension.toLowerCase() == 'pdf';
    }
    if (bytes != null && bytes.length >= 4) {
      return bytes[0] == 0x25 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x44 &&
          bytes[3] == 0x46;
    }
    return false;
  }
  static Future<Uint8List> compressPdfBytes(
    Uint8List bytes, {
    String? fileName,
    int compressionLevel = pdfCompressionLevel,
  }) async {
    try {
      final zstandard = Zstandard();
      final compressedBytes = await zstandard.compress(bytes, compressionLevel);
      if (compressedBytes == null || compressedBytes.isEmpty) {
        AppLogger.w(
          'PDF compression returned null or empty for ${fileName ?? "unknown"}, using original',
        );
        return bytes;
      }
      return compressedBytes;
    } catch (e, stackTrace) {
      AppLogger.e(
        'Error compressing PDF ${fileName ?? "unknown"}',
        e,
        stackTrace,
      );
      return bytes;
    }
  }
  static Future<Uint8List> compressFileForBase64(
    Uint8List bytes, {
    String? fileExtension,
    String? fileName,
  }) async {
    final isPdf = _isPdfFile(fileExtension, bytes);
    if (isPdf) {
      return await compressPdfBytes(bytes, fileName: fileName);
    } else {
      return await compressImageForBase64(bytes, fileName: fileName);
    }
  }
}