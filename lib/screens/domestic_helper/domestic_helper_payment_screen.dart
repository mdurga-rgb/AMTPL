import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../core/utils/app_logger.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../widgets/html_stub.dart'
    if (dart.library.html) 'dart:html'
    as html;
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/domestic_helper_provider.dart';
import '../../core/services/payment_service.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../widgets/currency_symbol_widget.dart';
import '../widgets/language_toggle_button.dart';
class DomesticHelperPaymentScreen extends StatefulWidget {
  const DomesticHelperPaymentScreen({super.key});
  @override
  State<DomesticHelperPaymentScreen> createState() =>
      _DomesticHelperPaymentScreenState();
}
class _DomesticHelperPaymentScreenState
    extends State<DomesticHelperPaymentScreen> {
  String? _selectedPaymentMethod;
  bool _isLoading = false;
  final PaymentService _paymentService = PaymentService();
  final TextEditingController _proposalNumberController = TextEditingController();
  final TextEditingController _insuredNameController = TextEditingController();
  final TextEditingController _premiumAmountController = TextEditingController();
  String? _proposalNumber;
  double? _premiumAmount;
  @override
  void initState() {
    super.initState();
    _loadRouteData();
  }
  @override
  void dispose() {
    _proposalNumberController.dispose();
    _insuredNameController.dispose();
    _premiumAmountController.dispose();
    super.dispose();
  }
  void _loadRouteData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final routeData =
          GoRouterState.of(context).extra as Map<String, dynamic>?;
      if (routeData != null) {
        final provider = Provider.of<DomesticHelperProvider>(
          context,
          listen: false,
        );
        final proposalNumber = routeData['proposalNumber']?.toString() ?? '';
        final premiumAmount = routeData['amount'] is num
            ? (routeData['amount'] as num).toDouble()
            : double.tryParse(routeData['amount']?.toString() ?? '');
        final insuredName = provider.policyHolderName ?? '';
        setState(() {
          _proposalNumber = proposalNumber.isNotEmpty ? proposalNumber : null;
          _premiumAmount = premiumAmount;
        });
        _proposalNumberController.text = proposalNumber;
        _insuredNameController.text = insuredName;
        if (premiumAmount != null && premiumAmount > 0) {
          if (premiumAmount == premiumAmount.truncateToDouble()) {
            _premiumAmountController.text = premiumAmount.toInt().toString();
          } else {
            _premiumAmountController.text = premiumAmount.toStringAsFixed(2);
          }
        }
      }
    });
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
      errorBuilder: (context, error, stackTrace) {
        return Icon(fallbackIcon, size: height, color: AppColors.primary);
      },
    );
  }
  Widget _buildPaymentMethodGrid(BuildContext context, bool isArabic) {
    final paymentMethods = [
      {
        'id': 'VISA'.tr(),
        'name': 'Visa',
        'logo': 'assets/paymentlogos/1.png',
        'icon': Icons.credit_card,
      },
      {
        'id': 'MASTERCARD'.tr(),
        'name': 'MasterCard',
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
        'name': 'Tabby',
        'logo': 'assets/paymentlogos/3.png',
        'icon': Icons.payment,
      },
      if (!kIsWeb && Platform.isIOS)
        {
          'id': 'APPLE_PAY',
          'name': 'Apple Pay',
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
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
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
                  method['name'] as String,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textPrimary,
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
    if (_selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select payment method'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_proposalNumber == null || _proposalNumber!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Proposal number not available'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (_premiumAmount == null || _premiumAmount! <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Invalid premium amount'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() {
      _isLoading = true;
    });
    try {
      final provider = Provider.of<DomesticHelperProvider>(
        context,
        listen: false,
      );
      final mobileNumber = provider.policyHolderMobile ?? '';
      final customerEmail = provider.policyHolderEmail;
      Map<String, dynamic> result;
      if (_selectedPaymentMethod == 'TABBY'.tr()) {
        AppLogger.d('🔍 [DOMESTIC_HELPER_PAYMENT] Processing Tabby payment');
        result = await _paymentService.processTabbyPayment(
          type: 'Quote',
          lob: 'Domestic Helper',
          quotationNo: _proposalNumber!,
          policyNo: '',
          endorsementNo: '',
          mobileNumber: mobileNumber,
          amount: _premiumAmount!,
          customerEmail: customerEmail,
        );
      } else {
        AppLogger.d(
          '🔍 [DOMESTIC_HELPER_PAYMENT] Processing card payment: $_selectedPaymentMethod',
        );
        result = await _paymentService.processCardPayment(
          type: 'Quote',
          lob: 'Domestic Helper',
          quotationNo: _proposalNumber!,
          policyNo: '',
          endorsementNo: '',
          mobileNumber: mobileNumber,
          amount: _premiumAmount!,
          customerEmail: customerEmail,
          paymentOption: _selectedPaymentMethod == 'APPLE_PAY'
              ? null
              : _selectedPaymentMethod!,
        );
      }
      final merchantReference = result['merchantReference']?.toString();
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      if (result['success'.tr()] == true && result['paymentFormHtml'] != null) {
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
      } else {
        AppLogger.d(
          '❌ [DOMESTIC_HELPER_PAYMENT] Payment form not available in result',
        );
        throw Exception(
          result['message']?.toString() ?? 'Failed to get payment form',
        );
      }
    } catch (e, stackTrace) {
      AppLogger.d(
        '❌ [DOMESTIC_HELPER_PAYMENT] ========== ERROR in _processPayment() ==========',
      );
      AppLogger.d('❌ [DOMESTIC_HELPER_PAYMENT] Error: $e');
      AppLogger.d('❌ [DOMESTIC_HELPER_PAYMENT] Stack trace: $stackTrace');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString(),
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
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
          'Popup was blocked. Please allow popups for this site.',
        );
      }
      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text('Processing payment...'.tr()),
            ],
          ),
        ),
      );
      Timer.periodic(const Duration(milliseconds: 500), (timer) {
        if (popup.closed ?? false) {
          timer.cancel();
          if (mounted) {
            Navigator.of(context).pop();
            context.go('/payment-result', extra: {
              'merchantReference': merchantReference,
            });
          }
        }
      });
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  Future<void> _openPaymentWebView(
    String paymentFormHtml,
    String paymentUrl,
    String merchantReference,
  ) async {
    if (kIsWeb) {
      throw Exception('WebView is only available on mobile');
    }
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(
              'Payment'.tr(),
            ),
          ),
          body: WebViewWidget(
            controller: WebViewController()
              ..setJavaScriptMode(JavaScriptMode.unrestricted)
              ..setNavigationDelegate(
                NavigationDelegate(
                  onNavigationRequest: (NavigationRequest request) {
                    if (request.url.contains('payment-result') ||
                        request.url.contains('success'.tr()) ||
                        request.url.contains('failure')) {
                      Navigator.of(context).pop();
                      context.go('/payment-result', extra: {
                        'merchantReference': merchantReference,
                      });
                      return NavigationDecision.prevent;
                    }
                    return NavigationDecision.navigate;
                  },
                ),
              )
              ..loadRequest(Uri.dataFromString(
                paymentFormHtml,
                mimeType: 'text/html',
                encoding: Encoding.getByName('utf-8'),
              )),
          ),
        ),
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, DomesticHelperProvider>(
      builder: (context, languageProvider, themeProvider, provider, child) {
        final isArabic = languageProvider.language == 'ar';
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  context.go('/domestic-helper-premium');
                },
              ),
              title: Text('Payment'.tr()),
              actions: const [LanguageToggleButton()],
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                  children: [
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
                        children: [
                          Text(
                            'Payment Information'.tr(),
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Enter payment details to complete the transaction'.tr(),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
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
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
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
                            controller: _proposalNumberController,
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: 'Proposal Number'.tr(),
                              prefixIcon: const Icon(Icons.numbers),
                              filled: true,
                              fillColor: AppColors.surfaceVariant.withOpacity(0.5),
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
                          TextFormField(
                            controller: _insuredNameController,
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: 'Insured Name'.tr(),
                              prefixIcon: const Icon(Icons.person),
                              filled: true,
                              fillColor: AppColors.surfaceVariant.withOpacity(0.5),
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
                          TextFormField(
                            controller: _premiumAmountController,
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: 'Premium'.tr(),
                              prefixIcon: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: CurrencySymbolWidget(
                                  height: 20.0,
                                ),
                              ),
                              filled: true,
                              fillColor: AppColors.surfaceVariant.withOpacity(0.5),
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
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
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
                      onPressed: _isLoading ? null : _processPayment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: AppColors.primary.withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              'Pay Now'.tr(),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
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
}