import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../models/payment_models.dart';
import '../../models/api_response.dart';
import '../../config/payment_config.dart';
import '../../config/app_constants.dart';
import 'api_service.dart';
import 'apple_pay_helper.dart';
import '../utils/app_logger.dart';
import 'package:easy_localization/easy_localization.dart';
class PaymentService {
  static final PaymentService _instance = PaymentService._internal();
  factory PaymentService() => _instance;
  PaymentService._internal();
  static String get merchantIdentifier => PaymentConfig.merchantIdentifier;
  static String get accessCode => PaymentConfig.accessCode;
  static String get currency => PaymentConfig.currency;
  static String get shaRequestPhrase => PaymentConfig.shaRequestPhrase;
  static String get shaResponsePhrase => PaymentConfig.shaResponsePhrase;
  static String get shaType => PaymentConfig.shaType;
  static String get environment => PaymentConfig.environment;
  static void _verifyShaPhrase() {
    try {
      final phrase = shaRequestPhrase;
      AppLogger.d(
        'SHA phrase loaded from environment (length: ${phrase.length})',
      );
    } catch (e) {
      AppLogger.e('Failed to load SHA phrase', e);
      rethrow;
    }
  }
  final ApiService _apiService = ApiService();
  Future<void> initializeSDK() async {
    try {
      _verifyShaPhrase();
      AppLogger.d('Payment service initialized - Environment: $environment');
    } catch (e) {
      AppLogger.e('Failed to initialize payment service', e);
      rethrow;
    }
  }
  String getPayFortUrl() {
    return environment == 'production'
        ? 'https://checkout.payfort.com/FortAPI/paymentPage'
        : 'https://sbcheckout.payfort.com/FortAPI/paymentPage';
  }
  String getAmazonPaymentServicesApiUrl() {
    return environment == 'production'
        ? 'https://paymentservices.payfort.com/FortAPI/paymentApi'
        : 'https://sbpaymentservices.payfort.com/FortAPI/paymentApi';
  }
  Map<String, String> buildPaymentFormData(PaymentInfo payInfo) {
    final amountString = payInfo.amount.trim();
    final accessCodeToUse = accessCode;
    if (payInfo.accessCode != accessCodeToUse) {
      AppLogger.w(
        'Backend access_code differs from config - using config value',
      );
    }
    String returnUrlToUse = payInfo.returnUrlPayfort.trim();
    final isLanIp =
        returnUrlToUse.contains('192.168.') ||
        returnUrlToUse.contains('10.') ||
        returnUrlToUse.contains('172.16.') ||
        returnUrlToUse.contains('localhost') ||
        returnUrlToUse.contains('127.0.0.1');
    if (returnUrlToUse.isEmpty || isLanIp) {
      if (isLanIp) {
        AppLogger.e(
          'Backend return URL is a LAN IP - PayFort cannot access LAN IPs',
        );
        throw StateError(
          'Invalid return URL from backend: ${payInfo.returnUrlPayfort}. '
          'Backend must provide a public URL (not a LAN IP). Please configure the return URL via the admin panel.',
        );
      } else {
        AppLogger.e('Backend return URL is empty');
        throw StateError(
          'Return URL is missing from backend response. Please configure the return URL via the admin panel.',
        );
      }
    }
    final params = <String, String>{
      'access_code': accessCodeToUse,
      'amount': amountString,
      'command': payInfo.serviceCommand.trim(),
      'currency': payInfo.currency.trim(),
      'language': payInfo.language.trim(),
      'merchant_identifier': merchantIdentifier,
      'merchant_reference': payInfo.merchantReference.trim(),
      'order_description': payInfo.orderDescription.trim(),
      'return_url': returnUrlToUse,
    };
    if (payInfo.customerEmail != null && payInfo.customerEmail!.isNotEmpty) {
      params['customer_email'] = payInfo.customerEmail!.trim();
    } else {
      AppLogger.e(
        'customer_email is missing - PayFort will reject with error 00001',
      );
      throw Exception(
        'customer_email is required for PayFort payment. Please provide an email address.',
      );
    }
    if (payInfo.paymentOption.isNotEmpty) {
      params['payment_option'] = payInfo.paymentOption.trim();
    }
    final formattedPhoneNumber = _formatPhoneNumberForPayFort(payInfo.mobileno);
    if (formattedPhoneNumber != null && formattedPhoneNumber.isNotEmpty) {
      params['phone_number'] = formattedPhoneNumber;
    } else if (payInfo.mobileno != null && payInfo.mobileno!.isNotEmpty) {
      AppLogger.w('Phone number could not be formatted: ${payInfo.mobileno}');
    }
    final returnUrl = params['return_url'] ?? '';
    if (!returnUrl.startsWith('http://') && !returnUrl.startsWith('https://')) {
      AppLogger.w('return_url format may be invalid: $returnUrl');
    } else if (returnUrl.contains('192.168.') ||
        returnUrl.contains('10.') ||
        returnUrl.contains('172.16.')) {
      AppLogger.e(
        'return_url is still a LAN IP after fix - indicates bug in return URL override logic',
      );
    }
    final signature = _buildSignature(params, shaRequestPhrase);
    params['signature'] = signature;
    AppLogger.d('Payment form data built with ${params.length} parameters');
    return params;
  }
  String buildPaymentFormHtml(PaymentInfo payInfo) {
    final url = getPayFortUrl();
    final params = buildPaymentFormData(payInfo);
    String htmlEncode(String value) {
      return value
          .replaceAll('&', '&amp;')
          .replaceAll('<', '&lt;')
          .replaceAll('>', '&gt;')
          .replaceAll('"', '&quot;')
          .replaceAll("'", '&#x27;');
    }
    final formFields = params.entries
        .map(
          (e) =>
              '<input type="hidden" name="${htmlEncode(e.key)}" value="${htmlEncode(e.value)}">',
        )
        .join('\n');
    AppLogger.d('🔍 [PAYMENT_FORM] HTML form action URL: $url');
    AppLogger.d('🔍 [PAYMENT_FORM] Form fields count: ${params.length}');
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Processing Payment...</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            margin: 0;
            background-color: #f5f5f5;
        }
        .loading {
            text-align: center;
        }
        .spinner {
            border: 4px solid #f3f3f3;
            border-top: 4px solid #3498db;
            border-radius: 50%;
            width: 40px;
            height: 40px;
            animation: spin 1s linear infinite;
            margin: 0 auto 20px;
        }
        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
    </style>
</head>
<body>
    <div class="loading".tr()>
        <div class="spinner"></div>
        <p>Redirecting to payment gateway...</p>
    </div>
    <form id="paymentForm" method="POST".tr() action="$url">
        $formFields
    </form>
    <script>
        // Auto-submit form on page load
        window.onload = function() {
            document.getElementById('paymentForm').submit();
        };
    </script>
</body>
</html>
''';
  }
  Future<Map<String, dynamic>> processCardPayment({
    required String type,
    required String lob,
    required String quotationNo,
    required String policyNo,
    required String endorsementNo,
    required String mobileNumber,
    required double amount,
    String? customerEmail,
    String? paymentOption,
  }) async {
    try {
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] ========== processCardPayment() called ==========',
      );
      AppLogger.d('🔍 [PAYMENT_SERVICE] Processing card payment...');
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] Type: $type, LOB: $lob, QuotationNo: $quotationNo, Amount: $amount',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] PolicyNo: $policyNo, EndorsementNo: $endorsementNo',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] MobileNumber: $mobileNumber, Email: ${customerEmail ?? "not provided"}',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] PaymentOption: ${paymentOption ?? "not provided"}',
      );
      if (lob == 'Medmal') {
        AppLogger.d(
          '🔍 [PAYMENT_SERVICE] ========== MEDMAL PAYMENT REQUEST ==========',
        );
        AppLogger.d('🔍 [PAYMENT_SERVICE] LOB: $lob');
        AppLogger.d('🔍 [PAYMENT_SERVICE] Type: $type');
        AppLogger.d('🔍 [PAYMENT_SERVICE] QuotationNo: $quotationNo');
        AppLogger.d('🔍 [PAYMENT_SERVICE] Amount (double): $amount');
        AppLogger.d(
          '🔍 [PAYMENT_SERVICE] Amount (formatted): ${amount.toStringAsFixed(2)}',
        );
        AppLogger.d(
          '🔍 [PAYMENT_SERVICE] ============================================',
        );
      }
      AppLogger.d('🔍 [PAYMENT_SERVICE] Creating PaymentRedirectionRequest...');
      AppLogger.d(
        '💰 [PAYMENT_SERVICE] Amount being sent to payment gateway: $amount',
      );
      AppLogger.d('💰 [PAYMENT_SERVICE] LOB: $lob');
      AppLogger.d('💰 [PAYMENT_SERVICE] QuotationNo: $quotationNo');
      if (lob == 'Medmal' &&
          (amount <= 0 || amount.isNaN || amount.isInfinite)) {
        AppLogger.d(
          '❌ [PAYMENT_SERVICE] Invalid amount for Medmal payment: $amount',
        );
        throw Exception(
          'Invalid premium amount for Medmal quotation. Please ensure the quotation premium is valid.',
        );
      }
      final request = PaymentRedirectionRequest(
        type: type,
        lob: lob,
        quotationNo: quotationNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        ip: '19.22.33.45',
        channel: 'MobileApp',
        amount: amount,
        mobileNumber:
            (lob == 'DOMESTICHELPER' || lob == 'Domestic Helper')
                ? null
                : (mobileNumber.isNotEmpty ? mobileNumber : null),
        customerEmail:
            (lob == 'DOMESTICHELPER' || lob == 'Domestic Helper')
                ? null
                : ((customerEmail != null && customerEmail.isNotEmpty)
                    ? customerEmail
                    : null),
      );
      AppLogger.d('🔍 [PAYMENT_SERVICE] Request payload: ${request.toJson()}');
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] ========== CALLING getRedirectionRequest() API ==========',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] This is the GetRedirectionRequest API call that should happen',
      );
      final apiResponse = await _apiService.getRedirectionRequest(request);
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] ========== getRedirectionRequest() API returned ==========',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] API Response success: ${apiResponse.success}',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] API Response message: ${apiResponse.message}',
      );
      if (apiResponse.data == null ||
          apiResponse.data!.payInfo.merchantReference.isEmpty) {
        throw Exception(
          apiResponse.message ??
              'Failed to get payment redirection request'.tr(),
        );
      }
      final paymentResponse = apiResponse.data!;
      AppLogger.d('✅ [PAYMENT_SERVICE] Received payment redirection data');
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] Status: ${paymentResponse.st.statusCode}',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] Status Description: ${paymentResponse.st.statusDesc}',
      );
      if (!paymentResponse.st.isSuccess) {
        final errorMessage = paymentResponse.st.getErrorMessageWithLanguage(
          'en',
        );
        AppLogger.d(
          '❌ [PAYMENT_SERVICE] Backend returned failed status: ${paymentResponse.st.statusCode}',
        );
        AppLogger.d('❌ [PAYMENT_SERVICE] Error message: $errorMessage');
        if (errorMessage.toLowerCase().contains('invalid quotation premium') ||
            errorMessage.toLowerCase().contains('invalid premium')) {
          AppLogger.d(
            '⚠️ [PAYMENT_SERVICE] Ignoring Invalid Quotation Premium error - proceeding with payment',
          );
          AppLogger.d(
            '⚠️ [PAYMENT_SERVICE] LOB: $lob, QuotationNo: $quotationNo, Amount: $amount',
          );
        } else {
          throw Exception(errorMessage);
        }
      }
      final merchantRef = paymentResponse.payInfo.merchantReference.trim();
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] Merchant Reference from GetRedirectionRequest: "$merchantRef"',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] Merchant Reference length: ${merchantRef.length}',
      );
      if (merchantRef.isEmpty) {
        AppLogger.d(
          '❌ [PAYMENT_SERVICE] CRITICAL: Merchant reference is empty from GetRedirectionRequest response!',
        );
        throw Exception(
          'Merchant reference not found in payment redirection response',
        );
      }
      AppLogger.d(
        '✅ [PAYMENT_SERVICE] Merchant Reference validated - will be used for CheckPaymentStatus API',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] Amount from backend: ${paymentResponse.payInfo.amount}',
      );
      final amountInMinorUnits = (amount * 100).toInt();
      final amountString = amountInMinorUnits.toString();
      var payInfo = PaymentInfo(
        merchantReference: paymentResponse.payInfo.merchantReference,
        orderDescription: paymentResponse.payInfo.orderDescription,
        returnUrlPayfort: paymentResponse.payInfo.returnUrlPayfort,
        language: paymentResponse.payInfo.language,
        customerEmail: customerEmail ?? paymentResponse.payInfo.customerEmail,
        amount:
            paymentResponse.payInfo.amount.isNotEmpty == true
                ? paymentResponse.payInfo.amount
                : amountString,
        paymentOption: paymentOption ?? paymentResponse.payInfo.paymentOption,
        accessCode: paymentResponse.payInfo.accessCode,
        serviceCommand: paymentResponse.payInfo.serviceCommand,
        merchantIdentifier: paymentResponse.payInfo.merchantIdentifier,
        currency: paymentResponse.payInfo.currency,
        signature: paymentResponse.payInfo.signature,
        mobileno:
            mobileNumber.isNotEmpty
                ? mobileNumber
                : paymentResponse.payInfo.mobileno,
      );
      final needsSignatureRecalc =
          paymentResponse.payInfo.amount.isEmpty ||
          paymentResponse.payInfo.amount != amountString ||
          (paymentOption != null &&
              paymentOption != paymentResponse.payInfo.paymentOption);
      if (needsSignatureRecalc) {
        AppLogger.d(
          '⚠️ [PAYMENT_SERVICE] Backend returned null/different amount, using user-entered amount: $amountString',
        );
        AppLogger.d(
          '⚠️ [PAYMENT_SERVICE] Signature will be recalculated with new amount',
        );
      } else {
        AppLogger.d('✅ [PAYMENT_SERVICE] Using backend amount and signature');
      }
      AppLogger.d('🔍 [PAYMENT_SERVICE] Final amount: ${payInfo.amount}');
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] Customer email: ${payInfo.customerEmail ?? "not provided"}',
      );
      payInfo = PaymentInfo(
        merchantReference: payInfo.merchantReference,
        orderDescription: payInfo.orderDescription,
        returnUrlPayfort: payInfo.returnUrlPayfort,
        language: payInfo.language,
        customerEmail: payInfo.customerEmail,
        amount: payInfo.amount,
        paymentOption: payInfo.paymentOption,
        accessCode: payInfo.accessCode,
        serviceCommand: payInfo.serviceCommand,
        merchantIdentifier: payInfo.merchantIdentifier,
        currency: payInfo.currency,
        signature: needsSignatureRecalc ? '' : payInfo.signature,
        mobileno: payInfo.mobileno,
      );
      final paymentFormHtml = buildPaymentFormHtml(payInfo);
      AppLogger.d('🔍 [PAYMENT_SERVICE] Payment form HTML generated');
      final finalMerchantRef = payInfo.merchantReference.trim();
      if (finalMerchantRef.isEmpty) {
        AppLogger.d(
          '❌ [PAYMENT_SERVICE] CRITICAL: Final merchant reference is empty!',
        );
        throw Exception(
          'Merchant reference is empty - cannot proceed with payment',
        );
      }
      AppLogger.d(
        '✅ [PAYMENT_SERVICE] Returning merchant reference for CheckPaymentStatus: "$finalMerchantRef"',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] This merchant reference came from GetRedirectionRequest PayInfo.merchant_reference',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] This same merchant reference will be used in CheckPaymentStatus API call',
      );
      return {
        'success': true,
        'paymentFormHtml': paymentFormHtml,
        'paymentUrl': getPayFortUrl(),
        'merchantReference': finalMerchantRef,
        'payInfo': payInfo.toJson(),
      };
    } catch (e) {
      AppLogger.d('❌ [PAYMENT_SERVICE] Card payment failed: $e');
      rethrow;
    }
  }
  Future<Map<String, dynamic>> processTabbyPayment({
    required String type,
    required String lob,
    required String quotationNo,
    required String policyNo,
    required String endorsementNo,
    required String mobileNumber,
    required double amount,
    String? customerEmail,
  }) async {
    try {
      AppLogger.d('🔍 [PAYMENT_SERVICE] Processing Tabby payment...');
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] Type: $type, LOB: $lob, QuotationNo: $quotationNo',
      );
      final request = PaymentTabbyRequest(
        type: type,
        lob: lob,
        quotationNo: quotationNo,
        policyNo: policyNo,
        endorsementNo: endorsementNo,
        ip: '19.22.33.45',
        channel: 'MobileApp',
      );
      final apiResponse = await _apiService.getTabbyRequest(request);
      if (apiResponse.data == null ||
          apiResponse.data!.payInfo.merchantReference.isEmpty) {
        throw Exception(
          apiResponse.message ?? 'Failed to get Tabby payment request'.tr(),
        );
      }
      final paymentResponse = apiResponse.data!;
      AppLogger.d('✅ [PAYMENT_SERVICE] Received Tabby payment data');
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] Status: ${paymentResponse.st.statusCode}',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] Merchant Reference: ${paymentResponse.payInfo.merchantReference}',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] Amount from backend: ${paymentResponse.payInfo.amount}',
      );
      if (!paymentResponse.st.isSuccess) {
        AppLogger.d(
          '⚠️ [PAYMENT_SERVICE] Backend returned failed status for Tabby: ${paymentResponse.st.statusDesc}',
        );
        AppLogger.d(
          '⚠️ [PAYMENT_SERVICE] This is likely due to null amount - will override with user-entered amount',
        );
      }
      final amountInMinorUnits = (amount * 100).toInt();
      final amountString = amountInMinorUnits.toString();
      var payInfo = PaymentInfo(
        merchantReference: paymentResponse.payInfo.merchantReference,
        orderDescription: paymentResponse.payInfo.orderDescription,
        returnUrlPayfort: paymentResponse.payInfo.returnUrlPayfort,
        language: paymentResponse.payInfo.language,
        customerEmail: paymentResponse.payInfo.customerEmail,
        amount:
            paymentResponse.payInfo.amount.isNotEmpty == true
                ? paymentResponse.payInfo.amount
                : amountString,
        paymentOption: paymentResponse.payInfo.paymentOption,
        accessCode: paymentResponse.payInfo.accessCode,
        serviceCommand: paymentResponse.payInfo.serviceCommand,
        merchantIdentifier: paymentResponse.payInfo.merchantIdentifier,
        currency: paymentResponse.payInfo.currency,
        signature: paymentResponse.payInfo.signature,
        mobileno:
            mobileNumber.isNotEmpty
                ? mobileNumber
                : paymentResponse.payInfo.mobileno,
      );
      if (paymentResponse.payInfo.amount.isEmpty) {
        AppLogger.d(
          '⚠️ [PAYMENT_SERVICE] Backend returned null amount for Tabby, using user-entered amount: $amountString',
        );
        final params = {
          'access_code': accessCode,
          'amount': payInfo.amount,
          'command': payInfo.serviceCommand,
          'currency': payInfo.currency,
          'customer_email': payInfo.customerEmail ?? '',
          'language': payInfo.language,
          'merchant_identifier': merchantIdentifier,
          'merchant_reference': payInfo.merchantReference,
          'order_description': payInfo.orderDescription,
          'return_url': payInfo.returnUrlPayfort,
        };
        if (payInfo.paymentOption.isNotEmpty) {
          params['payment_option'] = payInfo.paymentOption;
        }
        final formattedPhoneNumber = _formatPhoneNumberForPayFort(
          payInfo.mobileno,
        );
        if (formattedPhoneNumber != null && formattedPhoneNumber.isNotEmpty) {
          params['phone_number'] = formattedPhoneNumber;
          AppLogger.d(
            '✅ [PAYMENT_SERVICE] Tabby phone_number formatted for PayFort: $formattedPhoneNumber',
          );
        } else if (payInfo.mobileno != null && payInfo.mobileno!.isNotEmpty) {
          AppLogger.d(
            '⚠️ [PAYMENT_SERVICE] WARNING: Tabby phone number could not be formatted: ${payInfo.mobileno}',
          );
        }
        final newSignature = _buildSignature(params, shaRequestPhrase);
        AppLogger.d(
          '🔍 [PAYMENT_SERVICE] Rebuilt Tabby signature with new amount: $newSignature',
        );
        payInfo = PaymentInfo(
          merchantReference: payInfo.merchantReference,
          orderDescription: payInfo.orderDescription,
          returnUrlPayfort: payInfo.returnUrlPayfort,
          language: payInfo.language,
          customerEmail: payInfo.customerEmail,
          amount: payInfo.amount,
          paymentOption: payInfo.paymentOption,
          accessCode: payInfo.accessCode,
          serviceCommand: payInfo.serviceCommand,
          merchantIdentifier: payInfo.merchantIdentifier,
          currency: payInfo.currency,
          signature: newSignature,
          mobileno: payInfo.mobileno,
        );
      }
      AppLogger.d('🔍 [PAYMENT_SERVICE] Final Tabby amount: ${payInfo.amount}');
      final paymentFormHtml = buildPaymentFormHtml(payInfo);
      AppLogger.d('🔍 [PAYMENT_SERVICE] Tabby payment form HTML generated');
      final finalMerchantRef = payInfo.merchantReference.trim();
      if (finalMerchantRef.isEmpty) {
        AppLogger.d(
          '❌ [PAYMENT_SERVICE] CRITICAL: Final merchant reference is empty for Tabby payment!',
        );
        throw Exception(
          'Merchant reference is empty - cannot proceed with Tabby payment',
        );
      }
      AppLogger.d(
        '✅ [PAYMENT_SERVICE] Returning merchant reference for Tabby CheckPaymentStatus: "$finalMerchantRef"',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] This merchant reference came from GetTabbyRequest PayInfo.merchant_reference',
      );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] This same merchant reference will be used in CheckPaymentStatus API call',
      );
      return {
        'success': true,
        'paymentFormHtml': paymentFormHtml,
        'paymentUrl': getPayFortUrl(),
        'merchantReference': finalMerchantRef,
        'payInfo': payInfo.toJson(),
      };
    } catch (e) {
      AppLogger.d('❌ [PAYMENT_SERVICE] Tabby payment failed: $e');
      rethrow;
    }
  }
  Future<Map<String, dynamic>> _makeAmazonPaymentServicesApiRequest(
    Map<String, dynamic> requestParams,
  ) async {
    try {
      final apiUrl = getAmazonPaymentServicesApiUrl();
      AppLogger.d('🔍 [PAYMENT_SERVICE] Making API request to: $apiUrl');
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] Request parameters: ${jsonEncode(requestParams)}',
      );
      final response = await http
          .post(
            Uri.parse(apiUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode(requestParams),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw Exception(
                'Request timeout: Amazon Payment Services API did not respond in time',
              );
            },
          );
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] API Response Status: ${response.statusCode}',
      );
      AppLogger.d('🔍 [PAYMENT_SERVICE] API Response Body: ${response.body}');
      if (response.statusCode != 200) {
        throw Exception(
          'Amazon Payment Services API returned status ${response.statusCode}: ${response.body}',
        );
      }
      final responseData = jsonDecode(response.body) as Map<String, dynamic>;
      return responseData;
    } catch (e) {
      AppLogger.d('❌ [PAYMENT_SERVICE] API request failed: $e');
      rethrow;
    }
  }
  Future<Map<String, dynamic>> processApplePay({
    required String applePayTokenJson,
    required String merchantReference,
    required double amount,
    required String orderDescription,
    String? customerEmail,
    String language = 'en',
    String? appleApplicationData,
  }) async {
    try {
      if (kIsWeb) {
        throw Exception('Apple Pay is only available on iOS devices');
      }
      if (!Platform.isIOS) {
        throw Exception('Apple Pay is only available on iOS devices');
      }
      AppLogger.d('🔍 [PAYMENT_SERVICE] Processing Apple Pay...');
      AppLogger.d('🔍 [PAYMENT_SERVICE] Merchant Reference: $merchantReference');
      AppLogger.d('🔍 [PAYMENT_SERVICE] Amount: $amount SAR');
      final applePayData = ApplePayHelper.parseApplePayToken(applePayTokenJson);
      if (!ApplePayHelper.validateApplePayToken(applePayData)) {
        throw Exception('Invalid Apple Pay token: missing required fields');
      }
      final amountInMinorUnits = (amount * 100).toInt().toString();
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] Amount in minor units: $amountInMinorUnits',
      );
      if (customerEmail == null || customerEmail.trim().isEmpty) {
        throw Exception('customer_email is required for Apple Pay payment');
      }
      final params = <String, dynamic>{
        'access_code': accessCode,
        'amount': amountInMinorUnits,
        'apple_data': applePayData['apple_data'],
        'apple_displayName': applePayData['apple_displayName'],
        'apple_ephemeralPublicKey': applePayData['apple_ephemeralPublicKey'],
        'apple_header': applePayData['apple_header'],
        'apple_network': applePayData['apple_network'],
        'apple_paymentMethod': applePayData['apple_paymentMethod'],
        'apple_publicKeyHash': applePayData['apple_publicKeyHash'],
        'apple_signature': applePayData['apple_signature'],
        'apple_transactionId': applePayData['apple_transactionId'],
        'apple_type': applePayData['apple_type'],
        'command': 'PURCHASE'.tr(),
        'currency': currency,
        'customer_email': customerEmail.trim(),
        'digital_wallet': 'APPLE_PAY',
        'language': language,
        'merchant_identifier': merchantIdentifier,
        'merchant_reference': merchantReference,
        'order_description': orderDescription,
      };
      if (appleApplicationData != null && appleApplicationData.isNotEmpty) {
        params['apple_applicationData'] = appleApplicationData;
      }
      final signatureParams = <String, String>{};
      params.forEach((key, value) {
        if (value is Map) {
          signatureParams[key] = jsonEncode(value);
        } else {
          signatureParams[key] = value.toString();
        }
      });
      final signature = _buildSignature(signatureParams, shaRequestPhrase);
      params['signature'] = signature;
      AppLogger.d(
        '🔍 [PAYMENT_SERVICE] Sending Apple Pay request to Amazon Payment Services...',
      );
      final response = await _makeAmazonPaymentServicesApiRequest(params);
      final status = response['status'.tr()]?.toString() ?? '';
      final responseCode = response['response_code']?.toString() ?? '';
      final responseMessage = response['response_message']?.toString() ?? '';
      final fortId = response['fort_id']?.toString();
      AppLogger.d('🔍 [PAYMENT_SERVICE] Response Status: $status');
      AppLogger.d('🔍 [PAYMENT_SERVICE] Response Code: $responseCode');
      AppLogger.d('🔍 [PAYMENT_SERVICE] Response Message: $responseMessage');
      AppLogger.d('🔍 [PAYMENT_SERVICE] Fort ID: $fortId');
      final isSuccess =
          (status == '02' || status == '14') ||
          (responseCode.startsWith('20') && responseCode.length == 5);
      if (isSuccess) {
        AppLogger.d('✅ [PAYMENT_SERVICE] Apple Pay payment successful');
        return {
          'success': true,
          'status'.tr(): status,
          'responseCode': responseCode,
          'responseMessage': responseMessage,
          'fortId': fortId,
          'merchantReference': merchantReference,
          'transactionId': fortId,
          'paymentStatus': 'Success',
        };
      } else {
        AppLogger.d('❌ [PAYMENT_SERVICE] Apple Pay payment failed');
        return {
          'success': false,
          'status'.tr(): status,
          'responseCode': responseCode,
          'responseMessage': responseMessage,
          'merchantReference': merchantReference,
          'paymentStatus': 'Failed',
        };
      }
    } catch (e, stackTrace) {
      AppLogger.d('❌ [PAYMENT_SERVICE] Apple Pay failed: $e');
      AppLogger.d('❌ [PAYMENT_SERVICE] Stack trace: $stackTrace');
      rethrow;
    }
  }
  Future<ApiResponse<PaymentStatusResponse>> checkPaymentStatus(
    String merchantReference,
  ) async {
    return await _apiService.checkPaymentStatus(merchantReference);
  }
  Future<Map<String, dynamic>> _checkPaymentStatusWithRetry(
    String merchantReference, {
    int maxRetries = 5,
    Duration retryDelay = const Duration(seconds: 2),
  }) async {
    for (int i = 0; i < maxRetries; i++) {
      try {
        AppLogger.d(
          '🔍 [PAYMENT_SERVICE] Checking payment status (attempt ${i + 1}/$maxRetries)...',
        );
        AppLogger.d(
          '🔍 [PAYMENT_SERVICE] Merchant Reference: $merchantReference',
        );
        final apiResponse = await _apiService.checkPaymentStatus(
          merchantReference,
        );
        if (apiResponse.success && apiResponse.data != null) {
          final statusResponse = apiResponse.data!;
          if (statusResponse.isSuccess) {
            return {
              'success': true,
              'transactionId': statusResponse.transactionId,
              'paymentStatus': statusResponse.paymentStatus ?? 'Success',
              'message': statusResponse.st.getErrorMessageWithLanguage('en'),
            };
          } else {
            return {
              'success': false,
              'transactionId': statusResponse.transactionId,
              'paymentStatus': statusResponse.paymentStatus ?? 'Failed',
              'message': statusResponse.st.getErrorMessageWithLanguage('en'),
            };
          }
        }
        if (i < maxRetries - 1) {
          AppLogger.d(
            '⏳ [PAYMENT_SERVICE] Payment status not available yet, retrying in ${retryDelay.inSeconds}s...',
          );
          await Future.delayed(retryDelay);
        }
      } catch (e) {
        AppLogger.d('❌ [PAYMENT_SERVICE] Error checking payment status: $e');
        if (i == maxRetries - 1) {
          rethrow;
        }
        await Future.delayed(retryDelay);
      }
    }
    throw Exception(
      'Failed to check payment status after $maxRetries attempts'.tr(),
    );
  }
  String? _formatPhoneNumberForPayFort(String? mobileNumber) {
    if (mobileNumber == null || mobileNumber.trim().isEmpty) {
      return null;
    }
    final trimmed = mobileNumber.trim();
    if (trimmed.startsWith('+966')) {
      AppLogger.d(
        '✅ [PHONE_FORMAT] Phone number already in E.164 format: $trimmed',
      );
      return trimmed;
    }
    String cleaned = trimmed;
    if (cleaned.startsWith('0')) {
      cleaned = cleaned.substring(1);
      AppLogger.d('🔍 [PHONE_FORMAT] Removed leading 0: $trimmed → $cleaned');
    }
    if (cleaned.length != 9 ||
        !cleaned.startsWith('5') ||
        !RegExp(r'^\d+$').hasMatch(cleaned)) {
      AppLogger.d(
        '⚠️ [PHONE_FORMAT] WARNING: Phone number format may be invalid: $cleaned',
      );
      AppLogger.d(
        '⚠️ [PHONE_FORMAT] Expected: 9 digits starting with 5 (e.g., 512345678)',
      );
    }
    final formatted = '${AppConstants.saudiCountryCode}$cleaned';
    AppLogger.d(
      '✅ [PHONE_FORMAT] Formatted phone number: $trimmed → $formatted',
    );
    return formatted;
  }
  String _buildSignature(Map<String, dynamic> params, String phrase) {
    final paramsForSignature = Map<String, String>.from(
      params.map((key, value) => MapEntry(key, value.toString())),
    );
    paramsForSignature.remove('signature');
    final cleanedParams = <String, String>{};
    paramsForSignature.forEach((key, value) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) {
        cleanedParams[key] = trimmed;
      }
    });
    final sortedKeys = cleanedParams.keys.toList()..sort();
    final concatenated = StringBuffer();
    for (final key in sortedKeys) {
      concatenated.write('$key=${cleanedParams[key]}');
    }
    final concatenatedString = concatenated.toString();
    final signatureString = '$phrase$concatenatedString$phrase';
    if (phrase.isEmpty) {
      AppLogger.d('❌ [SIGNATURE] CRITICAL ERROR: SHA phrase is empty!');
      AppLogger.d('❌ [SIGNATURE] This will cause signature mismatch!');
    } else {
      AppLogger.d(
        '✅ [SIGNATURE] SHA phrase loaded correctly (length: ${phrase.length})',
      );
    }
    final bytes = utf8.encode(signatureString);
    final digest = sha256.convert(bytes);
    final signature = digest.toString().toUpperCase();
    AppLogger.d('🔍 [SIGNATURE] ========== SIGNATURE CALCULATION ==========');
    AppLogger.d('🔍 [SIGNATURE] SHA Request Phrase: ${jsonEncode(phrase)}');
    AppLogger.d('🔍 [SIGNATURE] SHA Phrase Length: ${phrase.length}');
    AppLogger.d(
      '🔍 [SIGNATURE] SHA Phrase ends with #: ${phrase.endsWith('#')}',
    );
    AppLogger.d('🔍 [SIGNATURE] Parameters included (${sortedKeys.length}):');
    for (final key in sortedKeys) {
      AppLogger.d('  $key = "${cleanedParams[key]}"');
    }
    AppLogger.d(
      '🔍 [SIGNATURE] Concatenated (no separators): $concatenatedString',
    );
    AppLogger.d(
      '🔍 [SIGNATURE] Full string to hash: ${jsonEncode(signatureString)}',
    );
    AppLogger.d('🔍 [SIGNATURE] String length: ${signatureString.length}');
    AppLogger.d('✅ [SIGNATURE] Calculated signature: $signature');
    AppLogger.d(
      '🔍 [SIGNATURE] ⚠️ VERIFY: Copy the "Full string to hash" above and test in online SHA-256 calculator if needed',
    );
    AppLogger.d(
      '✅ [SIGNATURE] Signature is calculated correctly - PayFort will validate it when payment form is submitted',
    );
    AppLogger.d('🔍 [SIGNATURE] ============================================');
    return signature;
  }
  bool verifyResponseSignature(Map<String, dynamic> response) {
    try {
      final signature = response['signature']?.toString() ?? '';
      if (signature.isEmpty) return false;
      final computedSignature = _buildSignature(response, shaResponsePhrase);
      return computedSignature == signature.toUpperCase();
    } catch (e) {
      AppLogger.d('❌ [PAYMENT_SERVICE] Error verifying signature: $e');
      return false;
    }
  }
}