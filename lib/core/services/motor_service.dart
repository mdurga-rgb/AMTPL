import '../../models/motor_ddl_request.dart';
import '../../models/motor_ddl_response.dart';
import '../../models/motor_quote_request.dart';
import '../../models/api_response.dart';
import 'api_service.dart';

class MotorService {
  // Get motor dropdown lists
  static Future<MotorDdlResponse> getMotorDropdowns({
    required int regNo,
    required String insuredIdNo,
  }) async {
    final request = MotorDdlRequest(regNo: regNo, insuredIdNo: insuredIdNo);
    final response = await ApiService().getMotorDropdowns(request);
    
    if (response.success && response.data != null) {
      return response.data!;
    } else {
      throw MotorServiceException(
        response.message ?? 'Failed to fetch motor dropdowns',
        response.statusCode ?? 0,
      );
    }
  }

  // Submit motor quote
  static Future<Map<String, dynamic>> submitMotorQuote({
    required MotorQuoteRequest quoteRequest,
  }) async {
    final response = await ApiService().submitMotorQuote(quoteRequest);
    
    if (response.success && response.data != null) {
      return response.data!;
    } else {
      throw MotorServiceException(
        response.message ?? 'Failed to submit motor quote',
        response.statusCode ?? 0,
      );
    }
  }

  // Helper method to get filtered models based on selected make
  static List<DropdownItem> getFilteredModels(
    List<DropdownItem>? allModels,
    String? selectedMakeCode,
  ) {
    if (allModels == null || selectedMakeCode == null) {
      return [];
    }
    return allModels
        .where((model) => model.makeCode == selectedMakeCode)
        .toList();
  }

  // Helper method to validate quote request
  static String? validateQuoteRequest(MotorQuoteRequest request) {
    if (!request.isValid) {
      final missingFields = request.missingFields;
      return 'Missing required fields: ${missingFields.join(', ')}';
    }
    return null;
  }
}

class MotorServiceException implements Exception {
  final String message;
  final int statusCode;

  MotorServiceException(this.message, this.statusCode);

  @override
  String toString() => 'MotorServiceException: $message (Status: $statusCode)';
}
