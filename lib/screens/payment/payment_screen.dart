import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../widgets/html_stub.dart'
    if (dart.library.html) 'dart:html'
    as html;
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/medical_provider.dart';
import '../../core/services/payment_service.dart';
import '../../config/theme.dart';
import '../../core/utils/app_logger.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/security_utils.dart';
import '../widgets/language_toggle_button.dart';
import 'package:easy_localization/easy_localization.dart';
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}
class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _typeController = TextEditingController();
  final _quotationNoController = TextEditingController();
  final _policyNoController = TextEditingController();
  final _endorsementNoController = TextEditingController();
  final _amountController = TextEditingController();
  final _mobileNoController = TextEditingController();
  final _emailController = TextEditingController();
  final _policyHolderNameController = TextEditingController();
  String? _selectedType;
  String? _selectedLob;
  bool _isLoading = false;
  String? _selectedPaymentMethod;
  String? _paymentErrorMessage;
  Map<String, dynamic>? _quotationData;
  bool _isFromQuotationFlow = false;
  bool _isTestPaymentMode = false;
  final PaymentService _paymentService = PaymentService();
  final List<String> _typeOptions = [
    'Quote'.tr(),
    'Policy'.tr(),
    'Endorsement'.tr(),
  ];
  final List<String> _lobOptions = [
    'Motor'.tr(),
    'Medical'.tr(),
    'Travel'.tr(),
    'Medmal'.tr(),
    'Domestic Helper'.tr(),
  ];
  @override
  void initState() {
    super.initState();
    _initializePaymentSDK();
    _prefillFormFromRoute();
    _amountController.addListener(() {
      if (_paymentErrorMessage != null && mounted) {
        setState(() {
          _paymentErrorMessage = null;
        });
      }
    });
    _quotationNoController.addListener(() {
      if (_paymentErrorMessage != null && mounted) {
        setState(() {
          _paymentErrorMessage = null;
        });
      }
    });
    _mobileNoController.addListener(() {
      if (_paymentErrorMessage != null && mounted) {
        setState(() {
          _paymentErrorMessage = null;
        });
      }
    });
    _emailController.addListener(() {
      if (_paymentErrorMessage != null && mounted) {
        setState(() {
          _paymentErrorMessage = null;
        });
      }
    });
  }
  void _prefillFormFromRoute() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final routeData =
          GoRouterState.of(context).extra as Map<String, dynamic>?;
      AppLogger.d('Route data received: ${routeData != null ? 'YES' : 'NO'}');
      final isTestPayment =
          routeData == null ||
          routeData['quotationNo'] == null ||
          routeData['quotationNo'].toString().trim().isEmpty;
      if (mounted) {
        setState(() {
          _isTestPaymentMode = isTestPayment;
        });
      }
      if (routeData != null && mounted) {
        setState(() {
          _quotationData = Map<String, dynamic>.from(routeData);
          final routeType = routeData['type'] ?? routeData['type'.tr()];
          _isFromQuotationFlow =
              routeData['quotationNo'] != null &&
              routeData['quotationNo'].toString().isNotEmpty &&
              (routeType == 'Quote'.tr() ||
                  routeType == 'Quote' ||
                  routeType == null);
          if (routeType != null) {
            _selectedType = routeType;
          }
          if (routeData['lob'] != null) {
            final lobValue = routeData['lob'].toString();
            _selectedLob =
                (lobValue == 'DOMESTICHELPER'.tr())
                    ? 'Domestic Helper'.tr()
                    : lobValue;
          }
          if (routeData['quotationNo'] != null) {
            _quotationNoController.text = routeData['quotationNo'];
          } else if (routeData['proposalNumber'] != null) {
            _quotationNoController.text = routeData['proposalNumber'];
          }
          if (routeData['policyNo'] != null) {
            _policyNoController.text = routeData['policyNo'];
          }
          if (routeData['endorsementNo'] != null) {
            _endorsementNoController.text = routeData['endorsementNo'];
            final currentType = _selectedType ?? routeType;
            if ((currentType == 'Endorsement'.tr() ||
                    currentType == 'Endorsement') &&
                (_quotationNoController.text.isEmpty)) {
              _quotationNoController.text = routeData['endorsementNo'];
            }
          }
          if (routeData['amount'] != null) {
            final amountValue = routeData['amount'].toString().trim();
            double? amountNum;
            if (routeData['amount'] is num) {
              amountNum = (routeData['amount'] as num).toDouble();
            } else {
              amountNum = double.tryParse(amountValue);
            }
            if (amountNum != null && amountNum > 0) {
              final formattedAmount =
                  amountNum == amountNum.truncateToDouble()
                      ? amountNum.toInt().toString()
                      : amountNum.toStringAsFixed(2);
              _amountController.text = formattedAmount;
            } else if (amountNum != null && amountNum == 0) {
              _amountController.text = '0';
              AppLogger.w('Payment amount is zero');
            } else {
              final cleanedValue = amountValue.replaceAll(
                RegExp(r'[^\d.]'),
                '',
              );
              if (cleanedValue.isNotEmpty) {
                _amountController.text = cleanedValue;
                AppLogger.w('Failed to parse amount, using cleaned value');
              } else {
                _amountController.text = amountValue;
                AppLogger.w('Failed to parse amount, using original value');
              }
            }
          }
          if (routeData['mobileNumber'] != null) {
            _mobileNoController.text = routeData['mobileNumber'];
          }
          if (routeData['email'.tr()] != null) {
            _emailController.text = routeData['email'.tr()];
          }
          final currentLob = _selectedLob ?? routeData['lob'];
          final currentType = _selectedType ?? routeData['type'];
          if (currentLob == 'Medical' || currentLob == 'Medmal') {
            final authProvider = Provider.of<AuthProvider>(
              context,
              listen: false,
            );
            final registrationEmail = authProvider.user?.emailId;
            if (registrationEmail != null && registrationEmail.isNotEmpty) {
              _emailController.text = registrationEmail;
            } else {
              AppLogger.w(
                'No email found in registration data for $currentLob LOB',
              );
            }
            if (currentLob == 'Medical' && currentType == 'Endorsement') {
              final medicalProvider = Provider.of<MedicalProvider>(
                context,
                listen: false,
              );
              final companyDetails =
                  medicalProvider.bindInfoEndData?.companyDetails;
              final sponsorName =
                  companyDetails?.companyNameEn ??
                  companyDetails?.companyNameAr;
              if (sponsorName != null && sponsorName.isNotEmpty) {
                _policyHolderNameController.text = sponsorName;
              } else {
                AppLogger.w(
                  'No sponsor name found in bindInfoEndData for Medical Endorsement',
                );
              }
            }
          }
        });
        AppLogger.d('Form prefilled successfully');
      } else {
        AppLogger.w('No route data or widget not mounted');
      }
    });
  }
  Future<void> _initializePaymentSDK() async {
    try {
      await _paymentService.initializeSDK();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${'Failed to initialize payment service:'.tr()} $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  @override
  void dispose() {
    _typeController.dispose();
    _quotationNoController.dispose();
    _policyNoController.dispose();
    _endorsementNoController.dispose();
    _amountController.dispose();
    _mobileNoController.dispose();
    _emailController.dispose();
    _policyHolderNameController.dispose();
    super.dispose();
  }
  String? _validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter amount'.tr();
    }
    final amount = double.tryParse(value);
    if (amount == null || amount <= 0) {
      return 'Please enter a valid amount'.tr();
    }
    return null;
  }
  String? _validateEmail(String? value) {
    if (_selectedLob == 'Domestic Helper') {
      return null;
    }
    if (_selectedLob == 'Medical' || _selectedLob == 'Medmal') {
      if (value == null || value.trim().isEmpty) {
        return 'Email is required for medical payments'.tr();
      }
    }
    if (value == null || value.trim().isEmpty) {
      return 'Email is required for payment'.tr();
    }
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address'.tr();
    }
    return null;
  }
  bool _isPaymentDisabled(BuildContext context) {
    if (_isLoading) return true;
    if (_selectedLob == 'Domestic Helper') {
      return false;
    }
    if (_selectedLob == 'Medical' || _selectedLob == 'Medmal') {
      final email = _emailController.text.trim();
      if (email.isEmpty) {
        return true;
      }
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        final registrationEmail = authProvider.user?.emailId;
        if (registrationEmail == null || registrationEmail.trim().isEmpty) {
          return true;
        }
      } catch (e) {
        AppLogger.w('Could not access AuthProvider: $e');
        return true;
      }
    }
    return false;
  }
  Widget _buildPaymentLogo(
    String assetPath,
    double height,
    double width,
    IconData fallbackIcon,
  ) {
    return Image.asset(
      assetPath,
      height: height,
      width: width,
      fit: BoxFit.contain,
      cacheWidth: (width * 2).round(),
      cacheHeight: (height * 2).round(),
      errorBuilder: (context, error, stackTrace) {
        return Icon(fallbackIcon, size: height, color: AppColors.primary);
      },
    );
  }
  Widget _buildPaymentMethodGrid(BuildContext context, bool isArabic) {
    final paymentMethods = [
      {
        'id': 'VISA'.tr(),
        'name': 'Visa'.tr(),
        'logo': 'assets/paymentlogos/1.png',
        'icon': Icons.credit_card,
      },
      {
        'id': 'MASTERCARD'.tr(),
        'name': 'MasterCard'.tr(),
        'logo': 'assets/paymentlogos/2.png',
        'icon': Icons.credit_card,
      },
      {
        'id': 'MADA'.tr(),
        'name': 'MADA'.tr(),
        'logo': 'assets/paymentlogos/4.png',
        'icon': Icons.credit_card,
      },
      {
        'id': 'TABBY'.tr(),
        'name': 'Tabby'.tr(),
        'logo': 'assets/paymentlogos/3.png',
        'icon': Icons.payment,
      },
      if (!kIsWeb && Platform.isIOS)
        {
          'id': 'APPLE_PAY',
          'name': 'Apple Pay'.tr(),
          'logo': 'assets/paymentlogos/5.png',
          'icon': Icons.apple,
        },
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.1,
      ),
      itemCount: paymentMethods.length,
      itemBuilder: (context, index) {
        final method = paymentMethods[index];
        final isSelected = _selectedPaymentMethod == method['id'];
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedPaymentMethod = method['id'] as String;
              _paymentErrorMessage = null;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color:
                  isSelected
                      ? AppColors.primary.withOpacity(0.1)
                      : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.border,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildPaymentLogo(
                  method['logo'] as String,
                  40,
                  40,
                  method['icon'] as IconData,
                ),
                const SizedBox(height: 8),
                Text(
                  (method['name'] as String).tr(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    color:
                        isSelected ? AppColors.primary : AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  Future<void> _processPayment() async {
    setState(() {
      _paymentErrorMessage = null;
    });
    if (_selectedPaymentMethod == null || _selectedPaymentMethod!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please select payment method'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final currentLob = _selectedLob ?? 'Motor';
    if (currentLob != 'Domestic Helper') {
      if (_amountController.text.trim().isEmpty) {
        AppLogger.d('❌ [PAYMENT_SCREEN] Amount is empty - returning early');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please enter amount'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      final amount = double.tryParse(_amountController.text.trim());
      if (amount == null || amount <= 0) {
        AppLogger.d('❌ [PAYMENT_SCREEN] Amount is invalid - returning early');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please enter a valid amount'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
      if (currentLob == 'Medmal') {
        if (amount <= 0) {
          AppLogger.d(
            '❌ [PAYMENT_SCREEN] Medmal amount must be greater than 0: $amount',
          );
          setState(() {
            _paymentErrorMessage =
                'Invalid premium amount. Please ensure the quotation premium is valid.'
                    .tr();
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Invalid premium amount. Please ensure the quotation premium is valid.'
                    .tr(),
              ),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 4),
            ),
          );
          return;
        }
        AppLogger.d(
          '✅ [PAYMENT_SCREEN] Medmal amount validation passed: $amount',
        );
        AppLogger.d(
          '🔍 [PAYMENT_SCREEN] Medmal quotation number: ${_quotationNoController.text}',
        );
      }
      AppLogger.d('✅ [PAYMENT_SCREEN] Amount validation passed: $amount');
    }
    if (currentLob == 'Medical' || currentLob == 'Medmal') {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final registrationEmail = authProvider.user?.emailId;
      if (registrationEmail == null || registrationEmail.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No email registered. Please register first'.tr()),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
        return;
      }
      final email = _emailController.text.trim();
      if (email.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Email is required for medical payments'.tr()),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
        return;
      }
      if (email != registrationEmail.trim()) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'You must use the email registered during registration'.tr(),
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
        setState(() {
          _emailController.text = registrationEmail;
        });
        return;
      }
      final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
      if (!emailRegex.hasMatch(email)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please enter a valid email address'.tr()),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
        return;
      }
      AppLogger.d('$currentLob email validation passed');
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      double amount;
      if (currentLob == 'Domestic Helper') {
        final routeData =
            GoRouterState.of(context).extra as Map<String, dynamic>?;
        if (routeData != null && routeData['amount'] != null) {
          final amountValue = routeData['amount'];
          if (amountValue is num) {
            amount = amountValue.toDouble();
          } else {
            amount = double.tryParse(amountValue.toString()) ?? 0.0;
          }
        } else {
          amount = 0.0;
        }
      } else {
        final amountText = _amountController.text.trim();
        amount = double.parse(amountText);
      }
      final quotationNo = _quotationNoController.text.trim();
      final policyNo = _policyNoController.text.trim();
      final endorsementNo =
          currentLob == 'Domestic Helper'
              ? ''
              : _endorsementNoController.text.trim();
      final mobileNumber = _mobileNoController.text.trim();
      final email = _emailController.text.trim();
      final type = _selectedType ?? 'Quote'.tr();
      final lob =
          (_selectedLob == 'Domestic Helper')
              ? 'DOMESTICHELPER'
              : (_selectedLob ?? 'Motor');
      if (!SecurityUtils.isValidPaymentAmount(amount)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Invalid payment amount. Please contact support.'.tr(),
              ),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      AppLogger.d(
        'Processing payment - LOB: $lob, Type: $type, Amount: $amount',
      );
      Map<String, dynamic>? result;
      String? merchantReference;
      try {
        if (_selectedPaymentMethod == 'TABBY'.tr()) {
          AppLogger.d('Processing Tabby payment');
          result = await _paymentService.processTabbyPayment(
            type: type,
            lob: lob,
            quotationNo: quotationNo,
            policyNo: policyNo,
            endorsementNo: endorsementNo,
            mobileNumber: mobileNumber,
            amount: amount,
            customerEmail: email.isNotEmpty ? email : null,
          );
        } else {
          AppLogger.d('Processing card payment via hosted checkout');
          result = await _paymentService.processCardPayment(
            type: type,
            lob: lob,
            quotationNo: quotationNo,
            policyNo: policyNo,
            endorsementNo: endorsementNo,
            mobileNumber: mobileNumber,
            amount: amount,
            customerEmail: email.isNotEmpty ? email : null,
            paymentOption:
                _selectedPaymentMethod == 'APPLE_PAY'
                    ? null
                    : _selectedPaymentMethod!,
          );
        }
        merchantReference = result['merchantReference']?.toString();
        if (!mounted) return;
        setState(() {
          _isLoading = false;
        });
        if (result['success'] != true) {
          final errorMessage =
              result['message']?.toString() ??
              'Payment request failed. Please try again.'.tr();
          AppLogger.e('Payment request failed: $errorMessage');
          throw Exception(errorMessage);
        }
      } catch (e) {
        final errorMessage = e.toString().replaceFirst('Exception: ', '');
        AppLogger.e('Payment processing error: $errorMessage', e);
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _paymentErrorMessage = errorMessage;
        });
        return;
      }
      if (result['paymentFormHtml'] == null) {
        final errorMessage =
            result['message']?.toString() ??
            'Failed to get payment form. Please try again.'.tr();
        AppLogger.e('Payment form HTML is null in result');
        throw Exception(errorMessage);
      }
      final paymentFormHtml = result['paymentFormHtml'] as String;
      final paymentUrl = result['paymentUrl'] as String? ?? '';
      if (kIsWeb) {
        await _openPaymentPopup(
          paymentFormHtml,
          paymentUrl,
          merchantReference ?? '',
        );
      } else {
        await _openPaymentWebView(
          paymentFormHtml,
          paymentUrl,
          merchantReference ?? '',
        );
      }
    } catch (e, stackTrace) {
      AppLogger.e('Error in _processPayment()', e, stackTrace);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        _navigateToPaymentFailed(e.toString());
      }
    }
  }
  Future<void> _openPaymentPopup(
    String paymentFormHtml,
    String paymentUrl,
    String merchantReference,
  ) async {
    if (!kIsWeb) {
      throw Exception('Popup window is only available on web');
    }
    try {
      final blob = html.Blob([paymentFormHtml], 'text/html');
      final blobUrl = html.Url.createObjectUrlFromBlob(blob);
      final popup = html.window.open(
        blobUrl,
        'payfort_payment',
        'width=800,height=600,scrollbars=yes,resizable=yes',
      );
      if (popup == null) {
        throw Exception(
          'Popup was blocked. Please allow popups for this site.'.tr(),
        );
      }
      if (!mounted) return;
      bool isProcessing = false;
      Timer? pollTimer;
      void cleanup() {
        pollTimer?.cancel();
        pollTimer = null;
        try {
          html.Url.revokeObjectUrl(blobUrl);
        } catch (e) {
          AppLogger.d('⚠️ [PAYMENT] Error revoking blob URL: $e');
        }
      }
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => AlertDialog(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Processing payment...\nPlease complete the payment in the popup window.'
                        .tr(),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    cleanup();
                    try {
                      if (popup.closed != true) {
                        popup.close();
                      }
                    } catch (e) {
                      AppLogger.d('⚠️ [PAYMENT] Error closing popup: $e');
                    }
                    if (mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  child: Text('Cancel'.tr()),
                ),
              ],
            ),
      ).then((_) {
        cleanup();
      });
      pollTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
        if (isProcessing) {
          timer.cancel();
          return;
        }
        try {
          bool popupClosed = false;
          try {
            final closedValue = popup.closed;
            popupClosed = closedValue == true;
          } catch (e) {
            return;
          }
          if (popupClosed && !isProcessing) {
            isProcessing = true;
            timer.cancel();
            pollTimer = null;
            cleanup();
            if (mounted) {
              Navigator.of(context).pop();
              AppLogger.d(
                '🔍 [PAYMENT] Popup closed, waiting for PayFort to process...',
              );
              await Future.delayed(const Duration(seconds: 2));
              await _checkPaymentStatus(merchantReference);
            }
          }
        } catch (e) {}
      });
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        _navigateToPaymentFailed('Failed to open payment window: $e');
      }
    }
  }
  Future<void> _openPaymentWebView(
    String paymentFormHtml,
    String paymentUrl,
    String merchantReference,
  ) async {
    final controller = WebViewController();
    bool isCheckingPaymentStatus = false;
    if (!kIsWeb) {
      controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    }
    void handlePaymentComplete() {
      if (isCheckingPaymentStatus || !mounted) return;
      isCheckingPaymentStatus = true;
      AppLogger.d(
        '🔍 [PAYMENT] Using original merchant reference for status check: $merchantReference',
      );
      AppLogger.d(
        '🔍 [PAYMENT] Closing payment page (no redirect) and checking payment status...',
      );
      Navigator.of(context).pop();
      Future.delayed(const Duration(milliseconds: 500)).then((_) {
        if (mounted) {
          _checkPaymentStatus(merchantReference);
        }
      });
    }
    controller.setNavigationDelegate(
      NavigationDelegate(
        onUrlChange: (UrlChange change) {
          final url = change.url;
          if (url != null) {
            AppLogger.d('🔍 [PAYMENT] URL changed: $url');
            final uri = Uri.tryParse(url);
            if (uri != null &&
                !uri.scheme.startsWith('https') &&
                !url.startsWith('amtpl://') &&
                !url.startsWith('http://localhost')) {
              AppLogger.d(
                '⚠️ [PAYMENT] Blocked navigation to non-HTTPS URL: ${uri.scheme}',
              );
              return;
            }
            if (url.contains('payment/success') ||
                url.contains('payment-callback') ||
                url.contains('return_url') ||
                (url.contains('apiamtpl.com') &&
                    !url.contains('sbcheckout') &&
                    !url.contains('sbsimulator')) ||
                url.contains('backToMerchant') ||
                url.contains('status=14') ||
                url.contains('status=02')) {
              AppLogger.d(
                '✅ [PAYMENT] Detected payment redirect in onUrlChange',
              );
              handlePaymentComplete();
            }
          }
        },
        onNavigationRequest: (NavigationRequest request) {
          final url = request.url;
          AppLogger.d('🔍 [PAYMENT] Navigation to: $url');
          final uri = Uri.tryParse(url);
          if (uri != null &&
              !uri.scheme.startsWith('https') &&
              !url.startsWith('amtpl://') &&
              !url.startsWith('http://localhost')) {
            AppLogger.d(
              '⚠️ [PAYMENT] Blocked navigation to non-HTTPS URL: ${uri.scheme}',
            );
            return NavigationDecision.prevent;
          }
          if (url.contains('payment/success') ||
              url.contains('payment-callback') ||
              url.contains('return_url') ||
              (url.contains('apiamtpl.com') &&
                  !url.contains('sbcheckout') &&
                  !url.contains('sbsimulator')) ||
              url.contains('backToMerchant') ||
              url.contains('status=14') ||
              url.contains('status=02')) {
            AppLogger.d(
              '✅ [PAYMENT] Detected payment redirect - closing page (no redirect) and checking status',
            );
            handlePaymentComplete();
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ),
    );
    try {
      await controller.loadHtmlString(paymentFormHtml, baseUrl: paymentUrl);
    } catch (e) {
      AppLogger.d('⚠️ [PAYMENT] Error loading HTML: $e');
      if (kIsWeb) {
        await controller.loadRequest(Uri.parse(paymentUrl));
      } else {
        rethrow;
      }
    }
    if (!mounted) return;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => PopScope(
            canPop: false,
            onPopInvoked: (didPop) async {
              if (didPop) return;
              final shouldCancel = await showDialog<bool>(
                context: context,
                builder:
                    (context) => AlertDialog(
                      title: Text('Cancel Payment?'.tr()),
                      content: Text(
                        'Are you sure you want to cancel this payment?'.tr(),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text('No'.tr()),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: Text('Yes'.tr()),
                        ),
                      ],
                    ),
              );
              if (shouldCancel == true && mounted) {
                Navigator.of(context).pop();
              }
            },
            child: Scaffold(
              appBar: AppBar(
                title: Text('Payment'.tr()),
                automaticallyImplyLeading: false,
                leading: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () async {
                    final shouldCancel = await showDialog<bool>(
                      context: context,
                      builder:
                          (context) => AlertDialog(
                            title: Text('Cancel Payment?'.tr()),
                            content: const Text(
                              'Are you sure you want to cancel this payment?',
                            ),
                            actions: [
                              TextButton(
                                onPressed:
                                    () => Navigator.of(context).pop(false),
                                child: Text('No'.tr()),
                              ),
                              TextButton(
                                onPressed:
                                    () => Navigator.of(context).pop(true),
                                child: Text('Yes'.tr()),
                              ),
                            ],
                          ),
                    );
                    if (shouldCancel == true && mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ),
              body: WebViewWidget(controller: controller),
            ),
          ),
    );
  }
  String? _extractMerchantReferenceFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final merchantRef =
          uri.queryParameters['vpc_MerchTxnRef'] ??
          uri.queryParameters['merchant_reference'] ??
          uri.queryParameters['merchantReference'] ??
          uri.queryParameters['merchant_reference_number'] ??
          uri.queryParameters['MerchTxnRef'.tr()];
      if (merchantRef != null && merchantRef.isNotEmpty) {
        AppLogger.d(
          '✅ [PAYMENT] Extracted merchant reference from URL: $merchantRef',
        );
        AppLogger.d('🔍 [PAYMENT] Full URL: $url');
        return merchantRef;
      } else {
        AppLogger.d(
          '⚠️ [PAYMENT] No merchant reference found in URL parameters',
        );
        AppLogger.d('🔍 [PAYMENT] URL: $url');
        AppLogger.d(
          '🔍 [PAYMENT] Available parameters: ${uri.queryParameters.keys}',
        );
      }
    } catch (e) {
      AppLogger.d(
        '⚠️ [PAYMENT] Error extracting merchant reference from URL: $e',
      );
    }
    return null;
  }
  Future<void> _checkPaymentStatus(String merchantReference) async {
    final merchantRef = merchantReference.trim();
    if (merchantRef.isEmpty) {
      AppLogger.d(
        '❌ [PAYMENT] CRITICAL: Cannot check payment status - merchant reference is empty',
      );
      AppLogger.d(
        '❌ [PAYMENT] Merchant reference should come from GetRedirectionRequest PayInfo.merchant_reference',
      );
      if (mounted) {
        _navigateToPaymentFailed('Merchant reference is missing'.tr());
      }
      return;
    }
    if (merchantRef.length < 5) {
      AppLogger.d(
        '❌ [PAYMENT] Invalid merchant reference format: "$merchantRef" (length: ${merchantRef.length})',
      );
      if (mounted) {
        _navigateToPaymentFailed('Invalid merchant reference format'.tr());
      }
      return;
    }
    if (!mounted) return;
    AppLogger.d('🔍 [PAYMENT] ========== CHECKING PAYMENT STATUS ==========');
    AppLogger.d(
      '🔍 [PAYMENT] Merchant reference from GetRedirectionRequest: "$merchantRef"',
    );
    AppLogger.d(
      '🔍 [PAYMENT] Merchant reference length: ${merchantRef.length}',
    );
    AppLogger.d(
      '🔍 [PAYMENT] This merchant reference will be sent to CheckPaymentStatus API',
    );
    AppLogger.d(
      '🔍 [PAYMENT] CheckPaymentStatus request format: {"merchant_reference": "$merchantRef"}',
    );
    AppLogger.d('✅ [PAYMENT] Merchant reference format validated');
    setState(() {
      _isLoading = true;
    });
    try {
      AppLogger.d(
        '⏳ [PAYMENT] Waiting 5 seconds for PayFort to process and sync payment...',
      );
      await Future.delayed(const Duration(seconds: 5));
      if (!mounted) return;
      AppLogger.d(
        '🔍 [PAYMENT] ========== CALLING CHECK PAYMENT STATUS ==========',
      );
      AppLogger.d('🔍 [PAYMENT] Calling checkPaymentStatus API');
      AppLogger.d(
        '🔍 [PAYMENT] Using merchant reference from GetRedirectionRequest: "$merchantRef"',
      );
      AppLogger.d(
        '🔍 [PAYMENT] CheckPaymentStatus request: {"merchant_reference": "$merchantRef"}',
      );
      AppLogger.d(
        '🔍 [PAYMENT] This API call will verify payment and trigger policy issuance',
      );
      AppLogger.d(
        '🔍 [PAYMENT] After successful payment, policies should be available via GetPolicyList',
      );
      final apiResponse = await _paymentService.checkPaymentStatus(merchantRef);
      AppLogger.d('🔍 [PAYMENT] ========== PAYMENT STATUS RESPONSE ==========');
      AppLogger.d('🔍 [PAYMENT] Response success: ${apiResponse.success}');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      AppLogger.d(
        '🔍 [PAYMENT] Payment status check response: success=${apiResponse.success}',
      );
      AppLogger.d(
        '🔍 [PAYMENT] Merchant Reference used (from GetRedirectionRequest): "$merchantRef"',
      );
      if (apiResponse.success && apiResponse.data != null) {
        final statusResponse = apiResponse.data!;
        AppLogger.d(
          '🔍 [PAYMENT] Payment status: ${statusResponse.paymentStatus}',
        );
        AppLogger.d(
          '🔍 [PAYMENT] Transaction ID: ${statusResponse.transactionId}',
        );
        AppLogger.d('🔍 [PAYMENT] Is Success: ${statusResponse.isSuccess}');
        if (mounted) {
          final actualPaymentStatus =
              statusResponse.paymentStatus?.trim() ?? '';
          final isPaymentSuccessful =
              actualPaymentStatus.toLowerCase() == 'success' &&
              statusResponse.isSuccess &&
              statusResponse.transactionId != null &&
              statusResponse.transactionId!.isNotEmpty;
          AppLogger.d(
            '🔍 [PAYMENT] Actual paymentStatus from API: "$actualPaymentStatus"',
          );
          AppLogger.d(
            '🔍 [PAYMENT] isSuccess getter: ${statusResponse.isSuccess}',
          );
          AppLogger.d(
            '🔍 [PAYMENT] Final validation - isPaymentSuccessful: $isPaymentSuccessful',
          );
          if (isPaymentSuccessful) {
            AppLogger.d(
              '✅ [PAYMENT] Payment successful, navigating to success screen',
            );
            _navigateToPaymentSuccess(
              transactionId: statusResponse.transactionId!,
              merchantReference: merchantRef,
              statusDesc:
                  statusResponse.st.statusDesc ??
                  'Your payment done successfully',
              statusDescAr: statusResponse.st.statusDescAr,
              paymentStatus:
                  actualPaymentStatus.isNotEmpty
                      ? actualPaymentStatus
                      : 'Success'.tr(),
            );
          } else {
            AppLogger.d('❌ [PAYMENT] Payment failed or incomplete');
            AppLogger.d(
              '❌ [PAYMENT] Reason: paymentStatus="$actualPaymentStatus", isSuccess=${statusResponse.isSuccess}, hasTransactionId=${statusResponse.transactionId != null && statusResponse.transactionId!.isNotEmpty}',
            );
            _navigateToPaymentFailed(
              statusResponse.st.getErrorMessageWithLanguage('en').isNotEmpty
                  ? statusResponse.st.getErrorMessageWithLanguage('en')
                  : 'Payment failed'.tr(),
              merchantReference: merchantRef,
              transactionId: statusResponse.transactionId ?? '',
              paymentStatus:
                  actualPaymentStatus.isNotEmpty
                      ? actualPaymentStatus
                      : 'Failed'.tr(),
            );
          }
        }
      } else {
        AppLogger.d('❌ [PAYMENT] Payment status check failed');
        String errorMessage =
            apiResponse.message ?? 'Payment status check failed';
        if (apiResponse.data != null) {
          final statusResponse = apiResponse.data!;
          final paymentStatus =
              statusResponse.paymentStatus?.toLowerCase() ?? '';
          final statusDesc = statusResponse.st.statusDesc?.toLowerCase() ?? '';
          final isOrderNotFound =
              paymentStatus.contains('order not found') ||
              paymentStatus.contains('not found') ||
              statusDesc.contains('order not found');
          if (isOrderNotFound) {
            errorMessage =
                'Payment order not found in system. This may be due to a processing delay. Please check your payment history or contact support.'
                    .tr();
            AppLogger.d(
              '⚠️ [PAYMENT] Order still not found after all retries - this may indicate a backend sync issue',
            );
          } else {
            final statusMsg = statusResponse.st.getErrorMessageWithLanguage(
              'en',
            );
            errorMessage =
                statusMsg.isNotEmpty
                    ? statusMsg
                    : (apiResponse.message ?? 'Payment status check failed');
            AppLogger.d(
              '❌ [PAYMENT] Actual payment failure (not order not found): $errorMessage',
            );
          }
        }
        if (mounted) {
          _navigateToPaymentFailed(
            errorMessage,
            merchantReference: merchantRef,
          );
        }
      }
    } catch (e) {
      AppLogger.d('❌ [PAYMENT] Error checking payment status: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        _navigateToPaymentFailed(
          'Failed to verify payment status. Please check your quotations.'.tr(),
        );
      }
    }
  }
  void _navigateToPaymentFailed(
    String errorMessage, {
    String? merchantReference,
    String? transactionId,
    String? paymentStatus,
  }) {
    final formData = {
      'type'.tr(): _selectedType ?? 'Quote'.tr(),
      'lob': _selectedLob ?? 'Motor',
      'quotationNo': _quotationNoController.text.trim(),
      'policyNo': _policyNoController.text.trim(),
      'endorsementNo': _endorsementNoController.text.trim(),
      'amount': _amountController.text.trim(),
      'mobileNumber': _mobileNoController.text.trim(),
      'email'.tr(): _emailController.text.trim(),
      'errorMessage': errorMessage,
      'merchantReference': merchantReference ?? '',
      'transactionId': transactionId ?? '',
      'paymentStatus': paymentStatus ?? errorMessage,
    };
    context.push('/payment-failed', extra: formData);
  }
  void _navigateToPaymentSuccess({
    required String transactionId,
    required String merchantReference,
    required String statusDesc,
    String? statusDescAr,
    required String paymentStatus,
  }) {
    final paymentData = {
      'quotationNo': _quotationNoController.text.trim(),
      'policyNo': _policyNoController.text.trim(),
      'endorsementNo': _endorsementNoController.text.trim(),
      'amount': _amountController.text.trim(),
      'transactionId': transactionId,
      'merchantReference': merchantReference,
      'statusDesc': statusDesc,
      'statusDescAr': statusDescAr,
      'paymentStatus': paymentStatus,
      'lob': _selectedLob ?? 'Motor',
      'type'.tr(): _selectedType ?? 'Quote'.tr(),
      if (_quotationData != null) ..._quotationData!,
    };
    context.pushReplacement('/payment-success', extra: paymentData);
  }
  Future<bool> _showExitConfirmationDialog() async {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.language == 'ar';
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: AppColors.warning),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Exit Payment?'.tr(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            content: Text(
              'Do you want to exit the payment?'.tr(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(
                  'No'.tr(),
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text('Yes'.tr()),
              ),
            ],
          ),
    );
    return result ?? false;
  }
  void _showPaymentResultDialog({
    required bool isSuccess,
    String? transactionId,
    required String message,
    String? merchantReference,
  }) {
    if (!isSuccess) {
      _navigateToPaymentFailed(
        message,
        merchantReference: merchantReference,
        transactionId: transactionId,
        paymentStatus: 'Failed'.tr(),
      );
      return;
    }
    if (transactionId != null &&
        transactionId.isNotEmpty &&
        merchantReference != null &&
        merchantReference.isNotEmpty) {
      _navigateToPaymentSuccess(
        transactionId: transactionId,
        merchantReference: merchantReference,
        statusDesc:
            message.isNotEmpty
                ? message
                : 'Your payment done successfully'.tr(),
        statusDescAr: null,
        paymentStatus: 'Success'.tr(),
      );
    } else {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.check_circle, color: AppColors.success),
                  const SizedBox(width: 8),
                  Text(
                    'Payment Success'.tr(),
                    style: TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(message),
                    if (merchantReference != null &&
                        merchantReference.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        '${'Merchant Reference'.tr()}: $merchantReference',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.go('/dashboard');
                  },
                  child: Text('OK'.tr()),
                ),
              ],
            ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, ThemeProvider>(
      builder: (context, languageProvider, themeProvider, child) {
        final isArabic = RtlHelper.isArabic(context);
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Text('Payment'.tr()),
              elevation: 0,
              backgroundColor: AppColors.background,
              leading: IconButton(
                icon: Icon(
                  RtlHelper.getRtlIcon(
                    context,
                    Icons.arrow_back_ios,
                    Icons.arrow_forward_ios,
                  ),
                ),
                onPressed: () async {
                  final shouldExit = await _showExitConfirmationDialog();
                  if (shouldExit && mounted) {
                    context.go('/quotes');
                  }
                },
              ),
              actions: const [LanguageToggleButton()],
            ),
            body: SafeArea(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                            context,
                          ),
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primary.withOpacity(0.1),
                                    AppColors.primary.withOpacity(0.05),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.payment,
                                    size: 48,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Payment Information'.tr(),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Enter payment details to complete the transaction'
                                        .tr(),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            if (_selectedType == 'Endorsement'.tr()) ...[
                              _buildEndorsementPolicyDetailsSection(isArabic),
                              const SizedBox(height: 24),
                              _buildEndorsementPolicyHolderSection(isArabic),
                              const SizedBox(height: 24),
                              _buildEndorsementPaymentSummarySection(isArabic),
                              const SizedBox(height: 24),
                            ],
                            if (_paymentErrorMessage != null) ...[
                              Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.error.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.error.withOpacity(0.3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.error_outline,
                                      color: AppColors.error,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _paymentErrorMessage!,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleSmall?.copyWith(
                                          color: AppColors.error,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Select Payment Method'.tr(),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _buildPaymentMethodGrid(context, isArabic),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppColors.border,
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextFormField(
                                    controller: _quotationNoController,
                                    readOnly: true,
                                    decoration: InputDecoration(
                                      labelText:
                                          _selectedType == 'Quote'.tr()
                                              ? ('Quotation Number'.tr())
                                              : _selectedType == 'Policy'.tr()
                                              ? ('Policy Number'.tr())
                                              : ('Endorsement Number'.tr()),
                                      prefixIcon: const Icon(Icons.numbers),
                                      filled: true,
                                      fillColor:
                                          _isFromQuotationFlow
                                              ? AppColors.surfaceVariant
                                                  .withOpacity(0.5)
                                              : AppColors.surfaceVariant,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: AppColors.border,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: AppColors.primary,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  if (_selectedType == 'Policy'.tr())
                                    TextFormField(
                                      controller: _policyNoController,
                                      decoration: InputDecoration(
                                        labelText:
                                            'Policy Number (Optional)'.tr(),
                                        prefixIcon: const Icon(
                                          Icons.description,
                                        ),
                                        filled: true,
                                        fillColor: AppColors.surfaceVariant,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.primary,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if (_selectedType == 'Policy'.tr())
                                    const SizedBox(height: 16),
                                  if (_selectedLob != 'Domestic Helper' &&
                                      _isTestPaymentMode &&
                                      _selectedType != 'Endorsement'.tr())
                                    TextFormField(
                                      controller: _endorsementNoController,
                                      readOnly:
                                          !_isTestPaymentMode &&
                                          _selectedType != 'Endorsement'.tr(),
                                      decoration: InputDecoration(
                                        labelText:
                                            'Endorsement Number (Optional)'
                                                .tr(),
                                        prefixIcon: const Icon(Icons.edit),
                                        filled: true,
                                        fillColor:
                                            _isTestPaymentMode ||
                                                    _selectedType ==
                                                        'Endorsement'.tr()
                                                ? AppColors.surfaceVariant
                                                : AppColors.surfaceVariant
                                                    .withOpacity(0.5),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.primary,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  if ((_isTestPaymentMode ||
                                          _selectedType ==
                                              'Endorsement'.tr()) &&
                                      _selectedLob != 'Domestic Helper')
                                    const SizedBox(height: 16),
                                  if (_selectedLob != 'Domestic Helper') ...[
                                    TextFormField(
                                      controller: _amountController,
                                      readOnly: !_isTestPaymentMode,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      decoration: InputDecoration(
                                        labelText: 'Amount'.tr(),
                                        prefixIcon: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 12,
                                          ),
                                          child: Text(
                                            '\uE900',
                                            style: TextStyle(
                                              fontFamily: 'saudi_riyal',
                                              fontSize: 18,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                        filled: true,
                                        fillColor:
                                            _isTestPaymentMode
                                                ? AppColors.surfaceVariant
                                                : AppColors.surfaceVariant
                                                    .withOpacity(0.5),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.primary,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                      validator: _validateAmount,
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  if (_selectedLob != 'Domestic Helper') ...[
                                    TextFormField(
                                      controller: _mobileNoController,
                                      readOnly: !_isTestPaymentMode,
                                      keyboardType: TextInputType.phone,
                                      decoration: InputDecoration(
                                        labelText: 'Mobile Number'.tr(),
                                        prefixIcon: const Icon(Icons.phone),
                                        hintText: '05XXXXXXXX'.tr(),
                                        filled: true,
                                        fillColor:
                                            _isTestPaymentMode
                                                ? AppColors.surfaceVariant
                                                : AppColors.surfaceVariant
                                                    .withOpacity(0.5),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.primary,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  if (_selectedLob != 'Domestic Helper')
                                    TextFormField(
                                      controller: _emailController,
                                      readOnly:
                                          _selectedLob == 'Medical' ||
                                          _selectedLob == 'Medmal' ||
                                          (!_isTestPaymentMode &&
                                              _selectedLob != 'Medical' &&
                                              _selectedLob != 'Medmal'),
                                      keyboardType: TextInputType.emailAddress,
                                      decoration: InputDecoration(
                                        labelText: 'Email'.tr(),
                                        prefixIcon: const Icon(Icons.email),
                                        hintText: 'example@email.com'.tr(),
                                        filled: true,
                                        fillColor:
                                            _isTestPaymentMode ||
                                                    _selectedLob == 'Medical' ||
                                                    _selectedLob == 'Medmal'
                                                ? AppColors.surfaceVariant
                                                : AppColors.surfaceVariant
                                                    .withOpacity(0.5),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: AppColors.primary,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                      validator: _validateEmail,
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed:
                          _isPaymentDisabled(context) ? null : _processPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: AppColors.primary.withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child:
                          _isLoading
                              ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                              : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.payment, size: 24),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Process Payment'.tr(),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildEndorsementPolicyDetailsSection(bool isArabic) {
    final uri = GoRouterState.of(context).uri;
    final endorsementNo =
        uri.queryParameters['endorsementNo'] ?? _endorsementNoController.text;
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    final companyDetails = medicalProvider.bindInfoEndData?.companyDetails;
    final sponsorName =
        companyDetails?.companyNameEn ?? companyDetails?.companyNameAr ?? 'N/A';
    final sponsorNo = companyDetails?.sponsorNo ?? 'N/A';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.policy, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'Policy Details'.tr(),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Client Name'.tr(), sponsorName),
          const SizedBox(height: 12),
          _buildInfoRow('Sponsor No'.tr(), sponsorNo),
          const SizedBox(height: 12),
          _buildInfoRow(
            'Endorsement No'.tr(),
            endorsementNo.isNotEmpty ? endorsementNo : 'N/A',
          ),
        ],
      ),
    );
  }
  Widget _buildEndorsementPolicyHolderSection(bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'Policy Holder Details'.tr(),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _policyHolderNameController,
            decoration: InputDecoration(
              labelText: 'Policy Holder Name'.tr(),
              prefixIcon: const Icon(Icons.person_outline),
              filled: true,
              fillColor: AppColors.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _mobileNoController,
            decoration: InputDecoration(
              labelText: 'Mobile Number'.tr(),
              prefixIcon: const Icon(Icons.phone),
              filled: true,
              fillColor: AppColors.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailController,
            decoration: InputDecoration(
              labelText: 'Email'.tr(),
              prefixIcon: const Icon(Icons.email),
              filled: true,
              fillColor: AppColors.surfaceVariant,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
            validator: _validateEmail,
          ),
        ],
      ),
    );
  }
  Widget _buildEndorsementPaymentSummarySection(bool isArabic) {
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    final premium = medicalProvider.premiumDetails?.premiumDetails;
    double gross = premium?.gross ?? 0.0;
    double vat = premium?.vat ?? 0.0;
    double total = premium?.totalPremium ?? 0.0;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                'Payment Summary'.tr(),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSummaryRow('Gross'.tr(), gross),
          const Divider(height: 24),
          _buildSummaryRow('VAT'.tr(), vat),
          const Divider(height: 24, thickness: 2),
          const SizedBox(height: 8),
          _buildSummaryRow('Total Premium'.tr(), total, isTotal: true),
        ],
      ),
    );
  }
  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
  Widget _buildSummaryRow(String label, double amount, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const SizedBox(width: 8),
        CurrencyFormatter.formatCurrencyWithImage(
          amount,
          imageSize: 16.0,
          textStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? AppColors.primary : null,
          ),
          spacing: 4.0,
          context: context,
        ),
      ],
    );
  }
}