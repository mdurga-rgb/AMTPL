import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/app_logger.dart';
class TranslationService {
  static const String _baseUrl = 'https://translate.googleapis.com/translate_a/single';
  static const Duration _timeout = Duration(seconds: 10);
  static Future<String?> translateArabicToEnglish(String arabicText) async {
    if (arabicText.isEmpty) {
      return null;
    }
    try {
      final encodedText = Uri.encodeComponent(arabicText);
      final url = Uri.parse('$_baseUrl?client=gtx&sl=ar&tl=en&dt=t&q=$encodedText');
      AppLogger.d('🔍 [TRANSLATION] Translating Arabic text: "$arabicText"');
      final response = await http.get(url).timeout(_timeout);
      if (response.statusCode == 200) {
        final dynamic jsonResponse = json.decode(response.body);
        if (jsonResponse is List &&
            jsonResponse.isNotEmpty &&
            jsonResponse[0] is List &&
            jsonResponse[0].isNotEmpty &&
            jsonResponse[0][0] is List &&
            jsonResponse[0][0].isNotEmpty) {
          final translatedText = jsonResponse[0][0][0] as String?;
          if (translatedText != null && translatedText.isNotEmpty) {
            AppLogger.d('✅ [TRANSLATION] Translation successful: "$translatedText"');
            return translatedText;
          } else {
            AppLogger.d('⚠️ [TRANSLATION] Translation result is empty');
            return null;
          }
        } else {
          AppLogger.d('⚠️ [TRANSLATION] Unexpected response format: ${response.body}');
          return null;
        }
      } else {
        AppLogger.d('❌ [TRANSLATION] HTTP error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      AppLogger.d('❌ [TRANSLATION] Error translating text: $e');
      return null;
    }
  }
}