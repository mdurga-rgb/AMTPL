import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../config/theme.dart';
import '../core/services/aps_payment_service.dart';
import 'payment_response_screen.dart';
import '../config/aps_config.dart';

class PaymentTestScreen extends StatefulWidget {
  const PaymentTestScreen({super.key});

  @override
  State<PaymentTestScreen> createState() => _PaymentTestScreenState();
}

class _PaymentTestScreenState extends State<PaymentTestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _amountController = TextEditingController(text: '10.00');

  String? _selectedPaymentMethod; // mastercard | visa | mada | applepay
  bool _isProcessing = false;
  WebViewController? _webViewController;
  bool _showWebView = false;
  bool _responseHandled = false; // Prevent handling the same response multiple times
  bool _useApplePay = false; // Track if Apple Pay was selected

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _handleProceed() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment method')),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
      _showWebView = true;
      _responseHandled = false; // Reset response handling flag
    });

    try {
      final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
      final proposalNo = DateTime.now().millisecondsSinceEpoch.toString();
      final merchantReference =
          'TEST-$proposalNo-${DateTime.now().millisecondsSinceEpoch}';

      String? paymentOption;
      bool useApplePay = false;

      if (_selectedPaymentMethod == 'mastercard') {
        paymentOption = 'MASTERCARD';
      } else if (_selectedPaymentMethod == 'visa') {
        paymentOption = 'VISA';
      } else if (_selectedPaymentMethod == 'mada') {
        paymentOption = 'MADA';
      } else if (_selectedPaymentMethod == 'applepay') {
        useApplePay = true;
        _useApplePay = true; // Track for WebView handling
        print('🍎 [APPLE_PAY] Apple Pay selected for payment');
        print('🍎 [APPLE_PAY] Merchant ID: ${ApsConfig.appleMerchantIdentifier}');
        print('🍎 [APPLE_PAY] Country Code: ${ApsConfig.countryCode}');
      } else {
        _useApplePay = false;
      }

      // Build payment HTML form
      final paymentHtml = ApsPaymentService.buildHostedPaymentPageHtml(
        amount: amount,
        merchantReference: merchantReference,
        customerEmail: _emailController.text.trim(),
        customerName: _nameController.text.trim(),
        phoneNumber: _mobileController.text.trim(),
        paymentOption: paymentOption,
        useApplePay: useApplePay,
        returnUrl: 'https://amtpl.app/payment/return', // This will be intercepted
        // Note: cancel_url is not supported for APS hosted checkout
      );

      print('💳 [PAYMENT] Loading payment form...');
      if (useApplePay) {
        print('🍎 [APPLE_PAY] Payment form will include Apple Pay parameters');
      }

      // Initialize WebView controller with Apple Pay support
      _webViewController = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(AppColors.background)
        // Apple Pay is automatically supported in WKWebView on iOS if:
        // 1. Apple Pay capability is enabled in Xcode
        // 2. Merchant ID is configured in entitlements
        // 3. Payment Processing Certificate is uploaded in APS dashboard
        // No special WebView configuration needed - WKWebView supports Apple Pay natively
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (String url) {
              print('🌐 [WEBVIEW] Page started: $url');
              
              // Only check for response URLs, NOT on payment form pages
              // Skip checking on paymentPage endpoints (these are the form pages where user enters card details)
              if (!url.contains('paymentPage') && !url.contains('paymentPageC')) {
                if (ApsPaymentService.isPaymentResponseUrl(url)) {
                  print('💳 [PAYMENT] Detected payment response URL on page start, intercepting...');
                  _handlePaymentResponse(url);
                }
              }
            },
            onPageFinished: (String url) async {
              print('🌐 [WEBVIEW] Page finished: $url');
              
              // If Apple Pay is selected, inject JavaScript to monitor for Apple Pay button clicks
              // APS hosted checkout may use JavaScript to trigger Apple Pay payment sheet
              if (_useApplePay && (url.contains('paymentPage') || url.contains('paymentPageC'))) {
                try {
                  // Wait a moment for page to fully render
                  await Future.delayed(const Duration(milliseconds: 500));
                  
                  // Inject JavaScript to check if Apple Pay button is present and handle clicks
                  final applePayScript = '''
                    (function() {
                      // Check if Apple Pay button exists on the page
                      var applePayButton = document.querySelector('[class*="apple"], [id*="apple"], [class*="Apple"], button[class*="pay"]');
                      if (applePayButton) {
                        console.log('🍎 Apple Pay button found on page');
                        // The button should automatically trigger Apple Pay when clicked
                        // WKWebView handles this natively if Apple Pay is configured
                        return 'APPLE_PAY_BUTTON_FOUND';
                      }
                      
                      // Also check for payment method buttons
                      var paymentButtons = document.querySelectorAll('button, [role="button"], .payment-button');
                      for (var i = 0; i < paymentButtons.length; i++) {
                        var btn = paymentButtons[i];
                        var text = btn.innerText || btn.textContent || '';
                        if (text.toLowerCase().indexOf('apple pay') !== -1 || 
                            text.toLowerCase().indexOf('applepay') !== -1) {
                          console.log('🍎 Apple Pay button found by text: ' + text);
                          return 'APPLE_PAY_BUTTON_FOUND';
                        }
                      }
                      
                      return 'NO_APPLE_PAY_BUTTON';
                    })();
                  ''';
                  
                  final applePayResult = await _webViewController?.runJavaScriptReturningResult(applePayScript);
                  print('🍎 [APPLE_PAY] Button check result: $applePayResult');
                } catch (e) {
                  print('⚠️ [APPLE_PAY] Error checking for Apple Pay button: $e');
                }
              }
              
              // Only check for response URLs, NOT on payment form pages
              // Skip checking on paymentPage endpoints (these are the form pages where user enters card details)
              if (!url.contains('paymentPage') && !url.contains('paymentPageC')) {
                if (ApsPaymentService.isPaymentResponseUrl(url)) {
                  print('💳 [PAYMENT] Detected payment response URL after page load, intercepting...');
                  _handlePaymentResponse(url);
                  return;
                }
              }
              
              // Check for backToMerchant endpoint - this is where APS prepares FINAL response
              // CRITICAL: The return_url (amtpl.app/payment/return) does NOT exist - it's just a placeholder
              // The actual payment response data is ON the backToMerchant page itself, typically in a form
              if (url.contains('backToMerchant')) {
                print('💳 [PAYMENT] Detected backToMerchant - extracting response data from page...');
                // Extract response data directly from the backToMerchant page
                // APS puts the response in a form that would POST to return_url, or in URL parameters
                try {
                  // Wait a moment for the page to fully load
                  await Future.delayed(const Duration(milliseconds: 500));
                  
                  // Inject JavaScript to extract response data from forms, URL params, or page content
                  final extractScript = '''
                    (function() {
                      var responseData = {};
                      
                      // Method 1: Check for form with action pointing to return_url
                      var forms = document.querySelectorAll('form');
                      for (var i = 0; i < forms.length; i++) {
                        var form = forms[i];
                        var action = form.action || '';
                        
                        // Check if form posts to return_url or amtpl.app
                        if (action.indexOf('return') !== -1 || action.indexOf('amtpl.app') !== -1) {
                          var inputs = form.querySelectorAll('input[type="hidden"]');
                          for (var j = 0; j < inputs.length; j++) {
                            var input = inputs[j];
                            if (input.name && input.value) {
                              responseData[input.name] = input.value;
                            }
                          }
                          
                          // If we found form data, return it
                          if (Object.keys(responseData).length > 0) {
                            return JSON.stringify(responseData);
                          }
                        }
                      }
                      
                      // Method 2: Check URL parameters (in case APS adds them to URL)
                      var urlParams = new URLSearchParams(window.location.search);
                      urlParams.forEach(function(value, key) {
                        responseData[key] = value;
                      });
                      
                      // Method 3: Check all forms on the page (fallback)
                      if (Object.keys(responseData).length === 0) {
                        forms = document.querySelectorAll('form');
                        for (var i = 0; i < forms.length; i++) {
                          var inputs = forms[i].querySelectorAll('input[type="hidden"]');
                          for (var j = 0; j < inputs.length; j++) {
                            var input = inputs[j];
                            if (input.name && input.value && 
                                (input.name.indexOf('response') !== -1 || 
                                 input.name.indexOf('fort') !== -1 ||
                                 input.name.indexOf('status') !== -1 ||
                                 input.name.indexOf('merchant') !== -1)) {
                              responseData[input.name] = input.value;
                            }
                          }
                        }
                      }
                      
                      // Method 4: Check for response data in any input fields
                      var allInputs = document.querySelectorAll('input');
                      for (var i = 0; i < allInputs.length; i++) {
                        var input = allInputs[i];
                        if (input.name && input.value) {
                          var name = input.name.toLowerCase();
                          if (name.includes('response_code') || 
                              name.includes('fort_id') || 
                              name.includes('status') ||
                              name.includes('merchant_reference')) {
                            responseData[input.name] = input.value;
                          }
                        }
                      }
                      
                      return JSON.stringify(responseData);
                    })();
                  ''';
                  
                  final extractResult = await _webViewController?.runJavaScriptReturningResult(extractScript);
                  print('🔍 [WEBVIEW] Extracted data from backToMerchant: $extractResult');
                  
                  if (extractResult != null && extractResult.toString().isNotEmpty && extractResult != 'null') {
                    try {
                      final extracted = jsonDecode(extractResult.toString());
                      
                      if (extracted is Map && extracted.isNotEmpty) {
                        // Check if we have final response parameters
                        final hasResponseCode = extracted.containsKey('response_code');
                        final hasFortId = extracted.containsKey('fort_id');
                        
                        if (hasResponseCode || hasFortId) {
                          print('✅ [PAYMENT] Found final response data in backToMerchant page');
                          
                          // Build response map with all extracted data
                          final responseMap = <String, dynamic>{};
                          
                          // Map all standard APS response fields
                          if (extracted.containsKey('response_code')) {
                            responseMap['response_code'] = extracted['response_code'];
                          }
                          if (extracted.containsKey('status')) {
                            responseMap['status'] = extracted['status'];
                          }
                          if (extracted.containsKey('fort_id')) {
                            responseMap['fort_id'] = extracted['fort_id'];
                          }
                          if (extracted.containsKey('merchant_reference')) {
                            responseMap['merchant_reference'] = extracted['merchant_reference'];
                          }
                          if (extracted.containsKey('response_message')) {
                            responseMap['response_message'] = extracted['response_message'];
                          }
                          if (extracted.containsKey('amount')) {
                            responseMap['amount'] = extracted['amount'];
                          }
                          if (extracted.containsKey('currency')) {
                            responseMap['currency'] = extracted['currency'];
                          }
                          if (extracted.containsKey('command')) {
                            responseMap['command'] = extracted['command'];
                          }
                          if (extracted.containsKey('access_code')) {
                            responseMap['access_code'] = extracted['access_code'];
                          }
                          if (extracted.containsKey('merchant_identifier')) {
                            responseMap['merchant_identifier'] = extracted['merchant_identifier'];
                          }
                          if (extracted.containsKey('signature')) {
                            responseMap['signature'] = extracted['signature'];
                          }
                          
                          // Use the extracted response data
                          print('💳 [PAYMENT] Using extracted response from backToMerchant page');
                          _handleExtractedResponse(responseMap);
                          return;
                        } else {
                          print('⚠️ [PAYMENT] backToMerchant page loaded but no final response parameters found yet');
                          // Wait a bit more in case APS is still loading the form
                          await Future.delayed(const Duration(milliseconds: 1000));
                          
                          // Try extraction again
                          final retryResult = await _webViewController?.runJavaScriptReturningResult(extractScript);
                          if (retryResult != null && retryResult.toString().isNotEmpty && retryResult != 'null') {
                            final retryExtracted = jsonDecode(retryResult.toString());
                            if (retryExtracted is Map && 
                                (retryExtracted.containsKey('response_code') || retryExtracted.containsKey('fort_id'))) {
                              print('✅ [PAYMENT] Found response data on retry extraction');
                              final retryResponseMap = Map<String, dynamic>.from(retryExtracted);
                              _handleExtractedResponse(retryResponseMap);
                              return;
                            }
                          }
                        }
                      }
                    } catch (e) {
                      print('⚠️ [PAYMENT] Error parsing extracted data: $e');
                    }
                  }
                  
                  print('⚠️ [PAYMENT] Could not extract response data from backToMerchant page');
                } catch (e) {
                  print('⚠️ [WEBVIEW] Error extracting data from backToMerchant: $e');
                }
                return;
              }
            },
            onNavigationRequest: (NavigationRequest request) {
              final url = request.url;
              print('🌐 [WEBVIEW] Navigation request: $url');

              // DO NOT intercept payment form pages (paymentPage, paymentPageC)
              // These are where the user enters card details
              if (url.contains('paymentPage') || url.contains('paymentPageC')) {
                return NavigationDecision.navigate;
              }

              // ALLOW intermediate redirects to complete normally
              // These include threeDsLoading, return3Ds, secure3dsSimulator, etc.
              // They are part of the payment processing flow, not final responses
              final intermediatePatterns = [
                'threeDsLoading',
                'return3Ds',
                'return3DsNotEnrolledStatus',
                'secure3dsSimulator',
                'redirectionResponse',
              ];
              
              bool isIntermediate = false;
              for (final pattern in intermediatePatterns) {
                if (url.contains(pattern)) {
                  isIntermediate = true;
                  break;
                }
              }
              
              if (isIntermediate) {
                // Allow intermediate redirects - these are normal processing steps
                return NavigationDecision.navigate;
              }

              // ONLY intercept FINAL payment response URLs (with response_code or fort_id)
              // This excludes intermediate vpc_* parameter URLs
              if (ApsPaymentService.isPaymentResponseUrl(url)) {
                print('💳 [PAYMENT] Detected FINAL payment response URL in navigation, intercepting...');
                // Use a microtask to handle response to avoid blocking navigation
                Future.microtask(() => _handlePaymentResponse(url));
                return NavigationDecision.prevent;
              }
              
              // Intercept return_url redirect - check if APS included response params in the redirect URL
              // Note: amtpl.app doesn't exist, but APS might include response params in the redirect attempt
              if (url.contains('amtpl.app/payment/return')) {
                print('💳 [PAYMENT] Detected return_url redirect attempt, checking for response params...');
                
                // Check if the redirect URL contains final response parameters
                if (ApsPaymentService.isPaymentResponseUrl(url)) {
                  print('✅ [PAYMENT] Found response params in return_url redirect URL');
                  Future.microtask(() => _handlePaymentResponse(url));
                  return NavigationDecision.prevent;
                } else {
                  // No response params in URL - the response data is likely already extracted from backToMerchant
                  // If we haven't handled it yet, it means APS might be redirecting without params
                  // In that case, response should have been extracted from backToMerchant page already
                  print('⚠️ [PAYMENT] return_url redirect has no params - response should be in backToMerchant page');
                  // Prevent navigation to non-existent domain
                  return NavigationDecision.prevent;
                }
              }

              // Allow all other navigation - let WebView handle redirects normally
              return NavigationDecision.navigate;
            },
            onWebResourceError: (WebResourceError error) {
              print('❌ [WEBVIEW] Resource error: ${error.description}');
              print('❌ [WEBVIEW] Error code: ${error.errorCode}');
              print('❌ [WEBVIEW] Failed URL: ${error.url}');
              
              final errorUrl = error.url;
              
              // Check if it's a 404 error on the payment page
              if (errorUrl != null && 
                  (errorUrl.contains('paymentPage') || errorUrl.contains('payfort.com')) &&
                  error.errorCode != -2) { // -2 is network error, other codes might be HTTP errors
                print('❌ [PAYMENT] Payment page error detected');
                
                // Show user-friendly error message
                if (mounted) {
                  setState(() {
                    _showWebView = false;
                    _webViewController = null;
                    _isProcessing = false;
                  });
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Payment gateway error. Please verify merchant account configuration in APS dashboard or contact support.'),
                      duration: Duration(seconds: 8),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            onUrlChange: (UrlChange change) {
              if (change.url != null) {
                print('🌐 [WEBVIEW] URL changed: ${change.url}');
                
                // ONLY check for FINAL payment response URLs (with response_code or fort_id)
                // DO NOT intercept intermediate redirects like threeDsLoading, return3Ds, etc.
                if (ApsPaymentService.isPaymentResponseUrl(change.url!)) {
                  print('💳 [PAYMENT] Detected FINAL payment response URL, intercepting...');
                  _handlePaymentResponse(change.url!);
                  return;
                }
                
                // Allow all intermediate redirects to complete normally
                // These include:
                // - threeDsLoading (3DS verification step)
                // - return3DsNotEnrolledStatus (3DS processing)
                // - secure3dsSimulator (sandbox testing)
                // - redirectionResponse (intermediate redirects)
                // The final response will come through backToMerchant → return_url
              }
            },
          ),
        )
        ..loadHtmlString(paymentHtml);

      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    } catch (e) {
      print('❌ [PAYMENT] Error initializing payment: $e');
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _showWebView = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to initialize payment: $e')),
        );
      }
    }
  }

  /// Handle payment response extracted from backToMerchant page (not from URL)
  void _handleExtractedResponse(Map<String, dynamic> responseData) {
    if (!mounted) return;
    
    print('💳 [PAYMENT] Processing extracted payment response: $responseData');
    
    // Mark as handled to prevent duplicate processing
    if (_responseHandled) {
      print('⚠️ [PAYMENT] Response already handled, ignoring duplicate');
      return;
    }
    _responseHandled = true;
    
    // Immediately close WebView when response is detected
    if (mounted) {
      setState(() {
        _showWebView = false;
        _isProcessing = true; // Show loading while processing response
      });
    }
    
    // Process the response data (same logic as _handlePaymentResponse)
    final responseCode = responseData['response_code']?.toString() ?? '';
    final status = responseData['status']?.toString() ?? responseData['response_status']?.toString() ?? '';
    final responseStatus = responseData['response_status']?.toString();
    final responseMessage = responseData['response_message']?.toString() ?? '';
    final fortId = responseData['fort_id']?.toString() ?? '';

    // Determine transaction status using APS response code mapping
    final transactionStatus = ApsPaymentService.determineTransactionStatus(
      responseCode: responseCode,
      status: status,
      responseStatus: responseStatus,
    );

    // Map transaction status to success/failure
    final isSuccess = transactionStatus == TransactionStatus.success;
    final isCancelled = transactionStatus == TransactionStatus.cancelled;
    final isPending = transactionStatus == TransactionStatus.pending;

    print('💳 [PAYMENT] Response Code: $responseCode');
    print('💳 [PAYMENT] Status: $status');
    print('💳 [PAYMENT] Response Status: $responseStatus');
    print('💳 [PAYMENT] Message: $responseMessage');
    print('💳 [PAYMENT] Fort ID: $fortId');
    print('💳 [PAYMENT] Transaction Status: $transactionStatus');
    print('💳 [PAYMENT] Is Success: $isSuccess');
    print('💳 [PAYMENT] Is Cancelled: $isCancelled');
    print('💳 [PAYMENT] Is Pending: $isPending');

    // Get user-friendly error message based on response code
    String userMessage = ApsPaymentService.getErrorMessageForCode(responseCode, responseMessage);
    
    // If message is still empty, use default based on status
    if (userMessage.isEmpty) {
      switch (transactionStatus) {
        case TransactionStatus.success:
          userMessage = 'Payment processed successfully';
          break;
        case TransactionStatus.cancelled:
          userMessage = 'Payment was cancelled by the user';
          break;
        case TransactionStatus.pending:
          userMessage = 'Payment is pending review. You will be notified once it\'s processed.';
          break;
        case TransactionStatus.failed:
          userMessage = 'Payment failed. Please try again or use a different payment method.';
          break;
        default:
          userMessage = 'Payment status unknown. Please contact support.';
      }
    }

    // Enhance response data with transaction status
    final enhancedData = Map<String, dynamic>.from(responseData)
      ..['transaction_status'] = transactionStatus.toString()
      ..['is_success'] = isSuccess
      ..['is_cancelled'] = isCancelled
      ..['is_pending'] = isPending;

    // Show payment result
    _showPaymentResult(isSuccess, enhancedData, userMessage);
  }

  void _handlePaymentResponse(String url) {
    // Prevent handling the same response multiple times
    if (_responseHandled) {
      print('⚠️ [PAYMENT] Response already handled, ignoring duplicate');
      return;
    }

    print('💳 [PAYMENT] Processing payment response from URL: $url');
    
    // Mark as handled to prevent duplicate processing
    _responseHandled = true;
    
    // Immediately close WebView when response is detected
    if (mounted) {
      setState(() {
        _showWebView = false;
        _isProcessing = true; // Show loading while processing response
      });
    }
    
    final responseData = ApsPaymentService.parsePaymentResponseFromUrl(url);
    
    if (responseData == null) {
      print('❌ [PAYMENT] Could not parse payment response');
      _showPaymentResult(false, null, 'Unable to parse payment response');
      return;
    }

    final responseCode = responseData['response_code']?.toString() ?? '';
    final status = responseData['status']?.toString() ?? responseData['response_status']?.toString() ?? '';
    final responseStatus = responseData['response_status']?.toString();
    final responseMessage = responseData['response_message']?.toString() ?? '';
    final fortId = responseData['fort_id']?.toString() ?? '';

    // Determine transaction status using APS response code mapping
    final transactionStatus = ApsPaymentService.determineTransactionStatus(
      responseCode: responseCode,
      status: status,
      responseStatus: responseStatus,
    );

    // Map transaction status to success/failure
    final isSuccess = transactionStatus == TransactionStatus.success;
    final isCancelled = transactionStatus == TransactionStatus.cancelled;
    final isPending = transactionStatus == TransactionStatus.pending;

    print('💳 [PAYMENT] Response Code: $responseCode');
    print('💳 [PAYMENT] Status: $status');
    print('💳 [PAYMENT] Response Status: $responseStatus');
    print('💳 [PAYMENT] Message: $responseMessage');
    print('💳 [PAYMENT] Fort ID: $fortId');
    print('💳 [PAYMENT] Transaction Status: $transactionStatus');
    print('💳 [PAYMENT] Is Success: $isSuccess');
    print('💳 [PAYMENT] Is Cancelled: $isCancelled');
    print('💳 [PAYMENT] Is Pending: $isPending');

    // Get user-friendly error message based on response code
    String userMessage = ApsPaymentService.getErrorMessageForCode(responseCode, responseMessage);
    
    // If message is still empty, use default based on status
    if (userMessage.isEmpty) {
      switch (transactionStatus) {
        case TransactionStatus.success:
          userMessage = 'Payment processed successfully';
          break;
        case TransactionStatus.cancelled:
          userMessage = 'Payment was cancelled by the user';
          break;
        case TransactionStatus.pending:
          userMessage = 'Payment is pending review. You will be notified once it\'s processed.';
          break;
        case TransactionStatus.failed:
          userMessage = 'Payment failed. Please try again or use a different payment method.';
          break;
        case TransactionStatus.unknown:
          userMessage = 'Payment status unknown. Please contact support.';
          break;
      }
    }

    // Add transaction status to response data
    final enhancedData = Map<String, dynamic>.from(responseData);
    enhancedData['transaction_status'] = transactionStatus.toString();
    enhancedData['is_cancelled'] = isCancelled;
    enhancedData['is_pending'] = isPending;

    // Close WebView and show result - this handles ALL scenarios (success, failure, pending, cancelled)
    _showPaymentResult(isSuccess, enhancedData, userMessage);
  }

  void _showPaymentResult(bool isSuccess, Map<String, dynamic>? transactionData, String message) {
    if (!mounted) return;

    // Clean up WebView - ALWAYS close on any response (success, failure, pending, cancelled, errors)
    setState(() {
      _showWebView = false;
      _webViewController = null;
      _isProcessing = false;
      _responseHandled = false; // Reset for next payment attempt
      _useApplePay = false; // Reset Apple Pay flag
    });

    // Navigate safely using SchedulerBinding to ensure we're outside any build cycle
    SchedulerBinding.instance.addPostFrameCallback((_) {
      // Double-check mounted state
      if (!mounted) return;
      
      // Navigate using GoRouter with query parameters
      // Pass success flag and transaction info via query params
      final successFlag = isSuccess ? 'true' : 'false';
      final merchantRef = transactionData?['merchant_reference']?.toString() ?? '';
      final responseCode = transactionData?['response_code']?.toString() ?? '';
      final fortId = transactionData?['fort_id']?.toString() ?? '';
      final responseMessage = transactionData?['response_message']?.toString() ?? '';
      
      final queryParams = <String, String>{
        'success': successFlag,
        if (merchantRef.isNotEmpty) 'merchant_ref': merchantRef,
        if (responseCode.isNotEmpty) 'response_code': responseCode,
        if (fortId.isNotEmpty) 'fort_id': fortId,
        if (responseMessage.isNotEmpty) 'response_message': responseMessage,
      };
      
      final queryString = queryParams.entries
          .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
          .join('&');
      
      // Use a microtask to ensure navigation happens after all current callbacks
      Future.microtask(() {
        if (!mounted) return;
        try {
          context.go('/payment-response?$queryString');
        } catch (e) {
          // If navigation fails, try again after a delay
          print('⚠️ [NAVIGATION] Navigation failed, retrying: $e');
          Future.delayed(const Duration(milliseconds: 200), () {
            if (mounted) {
              try {
                context.go('/payment-response?$queryString');
              } catch (e2) {
                print('❌ [NAVIGATION] Navigation retry also failed: $e2');
              }
            }
          });
        }
      });
    });
  }

  void _goBack() {
    if (_showWebView) {
      // If WebView is showing, hide it
      setState(() {
        _showWebView = false;
        _webViewController = null;
        _isProcessing = false;
        _responseHandled = false;
      });
    } else {
      // Otherwise, navigate back to dashboard
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Test Payment Service'),
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: Icon(
            _showWebView ? Icons.close : Icons.arrow_back,
            color: AppColors.primary,
          ),
          onPressed: _goBack,
        ),
      ),
      body: _showWebView
          ? _buildWebView()
          : _buildPaymentForm(),
    );
  }

  Widget _buildWebView() {
    if (_webViewController == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return WebViewWidget(controller: _webViewController!);
  }

  Widget _buildPaymentForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 2,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _amountController,
                      decoration: const InputDecoration(
                          labelText: 'Amount (SAR)', filled: true),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        final val = double.tryParse(v?.trim() ?? '');
                        if (val == null || val <= 0) return 'Enter a valid amount';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nameController,
                      decoration:
                          const InputDecoration(labelText: 'Name', filled: true),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Enter name' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _mobileController,
                      decoration:
                          const InputDecoration(labelText: 'Mobile', filled: true),
                      keyboardType: TextInputType.phone,
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Enter mobile' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailController,
                      decoration:
                          const InputDecoration(labelText: 'Email', filled: true),
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Enter email';
                        if (!v.contains('@')) return 'Enter valid email';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Method',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    const Divider(height: 24),
                    _methodTile('Mastercard / Visa', 'mastercard',
                        Icons.credit_card),
                    _methodTile('MADA', 'mada', Icons.account_balance),
                    _methodTile(
                        'Apple Pay', 'applepay', Icons.apple, disabled: false),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _handleProceed,
                child: _isProcessing
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Proceed to Payment'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _methodTile(
      String title, String value, IconData icon,
      {bool disabled = false}) {
    final selected = _selectedPaymentMethod == value;
    return ListTile(
      enabled: !disabled,
      leading: Icon(icon),
      title: Text(title),
      trailing: Radio<String>(
        value: value,
        groupValue: _selectedPaymentMethod,
        onChanged: disabled
            ? null
            : (v) => setState(() {
                  _selectedPaymentMethod = v;
                }),
      ),
      onTap: disabled
          ? null
          : () => setState(() {
                _selectedPaymentMethod = value;
              }),
    );
  }
}
