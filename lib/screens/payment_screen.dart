import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:flutter_amazonpaymentservices/flutter_amazonpaymentservices.dart';
import 'package:flutter_amazonpaymentservices/environment_type.dart' as APS;
import '../core/providers/motor_premium_provider.dart';
import '../core/providers/motor_details_provider.dart';
import '../config/theme.dart';
import '../core/services/aps_payment_service.dart';
import '../config/aps_config.dart';
import 'widgets/payment_method_card.dart';
import 'payment_response_screen.dart';
import 'widgets/language_toggle_button.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();

  String? _selectedPaymentMethod;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _populateFormData();
  }

  void _populateFormData() {
    final motorDetails =
        Provider.of<MotorDetailsProvider>(context, listen: false).motorDetails;

    if (motorDetails?.insuredInfo != null) {
      _nameController.text = motorDetails!.insuredInfo!.nameEng ?? '';
      _mobileController.text = motorDetails.insuredInfo!.mobileNo ?? '';
      _emailController.text = motorDetails.insuredInfo!.emailId ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final premiumData = Provider.of<MotorPremiumProvider>(context).premiumData;
    final motorDetails =
        Provider.of<MotorDetailsProvider>(context, listen: false).motorDetails;

    if (premiumData == null || motorDetails == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Payment'),
          backgroundColor: AppColors.background,
        ),
        body: const Center(
          child: Text('No premium data available. Please go back.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Payment',
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 0,
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        actions: const [LanguageToggleButton()],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 800;

          if (isDesktop) {
            // Desktop/Tablet: Two-column layout
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left column - Form
                  Expanded(
                    flex: 2,
                    child: _buildFormContent(
                      context,
                      motorDetails,
                      premiumData,
                    ),
                  ),
                  const SizedBox(width: 24),
                  // Right column - Summary
                  Expanded(
                    flex: 1,
                    child: _buildSummaryCard(context, premiumData),
                  ),
                ],
              ),
            );
          } else {
            // Mobile: Single column
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildSummaryCard(context, premiumData),
                  const SizedBox(height: 24),
                  _buildFormContent(context, motorDetails, premiumData),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildFormContent(BuildContext context, motorDetails, premiumData) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section 1: Confirm Policy Details
        _buildPolicyDetailsCard(context, motorDetails, premiumData),
        const SizedBox(height: 24),

        // Section 2: Policy Holder Details
        _buildHolderDetailsCard(context),
        const SizedBox(height: 24),

        // Section 3: Select Payment Method
        _buildPaymentMethodCard(context),
      ],
    );
  }

  Widget _buildPolicyDetailsCard(
    BuildContext context,
    motorDetails,
    premiumData,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '1. Confirm Policy Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const Divider(height: 24),
            _buildInfoRow(
              'Client Name',
              motorDetails.insuredInfo?.nameEng ?? 'N/A',
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              'Identity No',
              motorDetails.insuredInfo?.insuredIdNo ?? 'N/A',
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Quotation No/ID', premiumData.proposalNo ?? 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _buildHolderDetailsCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '2. Policy Holder Details',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const Divider(height: 24),
              TextFormField(
                controller: _nameController,
                enabled: false, // Read-only
                decoration: InputDecoration(
                  labelText: 'Policy Holder Name',
                  filled: true,
                  suffixIcon: const Icon(
                    Icons.lock,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _mobileController,
                enabled: false, // Read-only
                decoration: InputDecoration(
                  labelText: 'Mobile Number',
                  filled: true,
                  suffixIcon: const Icon(
                    Icons.lock,
                    color: AppColors.textSecondary,
                  ),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                enabled: false, // Read-only
                decoration: InputDecoration(
                  labelText: 'Email',
                  filled: true,
                  suffixIcon: const Icon(
                    Icons.lock,
                    color: AppColors.textSecondary,
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '3. Select Payment Method',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const Divider(height: 24),
            PaymentMethodCard(
              title: 'Master Card / Visa',
              description:
                  'You will be asked Master Card or Visa Card details on the next page.',
              icon: Icons.credit_card,
              isSelected: _selectedPaymentMethod == 'mastercard',
              onTap:
                  () => setState(() => _selectedPaymentMethod = 'mastercard'),
            ),
            const SizedBox(height: 12),
            PaymentMethodCard(
              title: 'MADA',
              description:
                  'You will be asked MADA card details on the next page.',
              icon: Icons.account_circle,
              isSelected: _selectedPaymentMethod == 'mada',
              onTap: () => setState(() => _selectedPaymentMethod = 'mada'),
            ),
            const SizedBox(height: 12),
            PaymentMethodCard(
              title: 'Tabby',
              description:
                  'Buy now, pay later service that allows you to split your purchase into interest-free payments.',
              icon: Icons.shopping_bag,
              isSelected: _selectedPaymentMethod == 'tabby',
              onTap: () => setState(() => _selectedPaymentMethod = 'tabby'),
            ),
            const SizedBox(height: 12),
            PaymentMethodCard(
              title: 'Apple Pay',
              description: 'Pay securely with Apple Pay on your device.',
              icon: Icons.apple,
              isSelected: _selectedPaymentMethod == 'applepay',
              onTap: () => setState(() => _selectedPaymentMethod = 'applepay'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, premiumData) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: AppColors.primary.withOpacity(0.1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SUMMARY',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('GROSS', style: TextStyle(color: AppColors.textSecondary)),
                Text(
                  '${premiumData.grossPremium?.toStringAsFixed(2) ?? '0.00'}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '+VAT(15%)',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                Text(
                  '${premiumData.vatAmount?.toStringAsFixed(2) ?? '0.00'}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Premium',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  '${premiumData.totalIncludingVat?.toStringAsFixed(2) ?? '0.00'} SAR',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${premiumData.totalIncludingVat?.toStringAsFixed(2) ?? '0.00'} SAR',
                    style: const TextStyle(
                      color: AppColors.background,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    'Includes all taxes and fees',
                    style: TextStyle(color: AppColors.textSecondary.withOpacity(0.7), fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isProcessing ? null : _handleProceed,
                      icon: const Icon(
                        Icons.arrow_forward,
                        color: AppColors.background,
                      ),
                      label: const Text(
                        'PROCEED',
                        style: TextStyle(color: AppColors.background),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.background.withOpacity(0.2),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(label, style: TextStyle(color: AppColors.textSecondary)),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleProceed() async {
    // Validate form and payment method selection
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields')),
      );
      return;
    }

    if (_selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a payment method')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      final premiumData =
          Provider.of<MotorPremiumProvider>(context, listen: false).premiumData;
      final motorDetails =
          Provider.of<MotorDetailsProvider>(
            context,
            listen: false,
          ).motorDetails;

      if (premiumData == null || motorDetails == null) {
        throw Exception('Premium data or motor details not available');
      }

      // Get amount and generate merchant reference
      final amount = premiumData.totalIncludingVat ?? 0.0;
      final proposalNo =
          premiumData.proposalNo ??
          DateTime.now().millisecondsSinceEpoch.toString();
      final merchantReference =
          'INS-$proposalNo-${DateTime.now().millisecondsSinceEpoch}';

      print('💳 [PAYMENT] Processing payment...');
      print('💳 [PAYMENT] Amount: $amount SAR');
      print('💳 [PAYMENT] Method: $_selectedPaymentMethod');
      print('💳 [PAYMENT] Merchant Reference: $merchantReference');

      // Handle different payment methods
      Map<String, dynamic>? result;

      if (_selectedPaymentMethod == 'applepay') {
        // Apple Pay
        result = await _processApplePay(
          amount: amount,
          merchantReference: merchantReference,
        );
      } else {
        // Card payment (MasterCard, Visa, MADA, Tabby)
        String? paymentOption;
        if (_selectedPaymentMethod == 'mastercard') {
          paymentOption = 'MASTERCARD';
        } else if (_selectedPaymentMethod == 'visa') {
          paymentOption = 'VISA';
        } else if (_selectedPaymentMethod == 'mada') {
          paymentOption = 'MADA';
        } else if (_selectedPaymentMethod == 'tabby') {
          // Tabby - will be handled through APS if supported
          // For now, treat as MADA or leave null to show all options
          paymentOption = 'MADA'; // Adjust as needed based on APS support
        }

        result = await _processCardPayment(
          amount: amount,
          merchantReference: merchantReference,
          paymentOption: paymentOption,
        );
      }

      if (mounted) {
        setState(() => _isProcessing = false);

        // Navigate to response screen
        Navigator.of(context).push(
          MaterialPageRoute(
            builder:
                (context) => PaymentResponseScreen(
                  transactionData: result,
                  isSuccess: result?['status'] == 'success',
                ),
          ),
        );
      }
    } on PlatformException catch (e) {
      print('❌ [PAYMENT] Payment error: ${e.message}');
      print('❌ [PAYMENT] Error details: ${e.details}');

      if (mounted) {
        setState(() => _isProcessing = false);

        // Show error dialog
        final code = (e.details is Map && (e.details as Map)['response_code'] != null)
            ? (e.details as Map)['response_code'].toString()
            : (e.message ?? '');
        _showErrorDialog(
          context,
          title: 'Payment Error',
          message: ApsPaymentService.getErrorMessageForCode(code, null),
        );
      }
    } catch (e) {
      print('❌ [PAYMENT] Unexpected error: $e');

      if (mounted) {
        setState(() => _isProcessing = false);

        _showErrorDialog(
          context,
          title: 'Error',
          message: ApsPaymentService.getErrorMessageForCode('', null),
        );
      }
    }
  }

  Future<Map<String, dynamic>> _processCardPayment({
    required double amount,
    required String merchantReference,
    String? paymentOption,
  }) async {
    print('💳 [PAYMENT] Processing card payment...');

    final requestParams = await ApsPaymentService.buildPaymentRequestAsync(
      amount: amount,
      merchantReference: merchantReference,
      customerEmail: _emailController.text,
      customerName: _nameController.text,
      phoneNumber: _mobileController.text,
      paymentOption: paymentOption,
    );

    print('💳 [PAYMENT] Request params: $requestParams');

    try {
      final result = await FlutterAmazonpaymentservices.normalPay(
        requestParams,
        ApsConfig.isProduction
            ? APS.EnvironmentType.production
            : APS.EnvironmentType.sandbox,
        isShowResponsePage: true,
      );

      print('✅ [PAYMENT] Payment result: $result');
      return {
        'status': 'success',
        'message': 'Payment processed successfully',
        'transactionId': result['fort_id'] ?? result['transaction_id'] ?? '',
        'raw': result,
      };
    } on PlatformException catch (e) {
      print('❌ [PAYMENT] Card payment error: ${e.message}');
      print('❌ [PAYMENT] Error details: ${e.details}');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _processApplePay({
    required double amount,
    required String merchantReference,
  }) async {
    print('🍎 [PAYMENT] Processing Apple Pay...');

    final requestParams = await ApsPaymentService.buildApplePayRequestAsync(
      amount: amount,
      merchantReference: merchantReference,
      customerEmail: _emailController.text,
      customerName: _nameController.text,
      phoneNumber: _mobileController.text,
    );

    print('🍎 [PAYMENT] Apple Pay params: $requestParams');

    try {
      final result = await FlutterAmazonpaymentservices.applePay(
        requestParams,
        ApsConfig.isProduction
            ? APS.EnvironmentType.production
            : APS.EnvironmentType.sandbox,
      );

      print('✅ [PAYMENT] Apple Pay result: $result');
      return {
        'status': 'success',
        'message': 'Apple Pay processed successfully',
        'transactionId': result['fort_id'] ?? result['transaction_id'] ?? '',
        'raw': result,
      };
    } on PlatformException catch (e) {
      print('❌ [PAYMENT] Apple Pay error: ${e.message}');
      print('❌ [PAYMENT] Error details: ${e.details}');

      if (e.code == 'APPLE_PAY_CANCELLED') {
        throw Exception('Apple Pay was cancelled by the user');
      } else if (e.code == 'PAYMENT_FAILED') {
        throw Exception('Payment failed: ${e.message}');
      }

      rethrow;
    }
  }

  void _showErrorDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
    );
  }
}
