import 'package:dio/dio.dart';
import '../../config/api_config.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class ApiTest {
  static Future<void> testApiConnection() async {
    final dio = Dio();
    try {
      AppLogger.d('🔍 Testing API connection...');
      final response = await dio.post(
        ApiConfig.fullLoginUrl,
        data: {
          "IdentityNo": "1023657495",
          "IpAddress": "12.32.464",
          "DeviceId": "0RTASR&987",
          "FCMId": "48546748",
          "MobileAppVersion".tr(): "1.0"
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      AppLogger.d('✅ API Test Success!');
      AppLogger.d('Status Code: ${response.statusCode}');
      AppLogger.d('Response: ${response.data}');
    } catch (e) {
      AppLogger.d('❌ API Test Failed: $e');
      if (e is DioException) {
        AppLogger.d('DioException Type: ${e.type}');
        AppLogger.d('DioException Message: ${e.message}');
        AppLogger.d('Response Data: ${e.response?.data}');
      }
    }
  }
}