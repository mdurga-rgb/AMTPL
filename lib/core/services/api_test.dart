import 'package:dio/dio.dart';
import '../../config/api_config.dart';

class ApiTest {
  static Future<void> testApiConnection() async {
    final dio = Dio();
    
    try {
      print('🔍 Testing API connection...');
      
      final response = await dio.post(
        ApiConfig.fullLoginUrl,
        data: {
          "IdentityNo": "1023657495",
          "IpAddress": "12.32.464",
          "DeviceId": "0RTASR&987",
          "FCMId": "48546748",
          "MobileAppVersion": "1.0"
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      
      print('✅ API Test Success!');
      print('Status Code: ${response.statusCode}');
      print('Response: ${response.data}');
      
    } catch (e) {
      print('❌ API Test Failed: $e');
      if (e is DioException) {
        print('DioException Type: ${e.type}');
        print('DioException Message: ${e.message}');
        print('Response Data: ${e.response?.data}');
      }
    }
  }
}
