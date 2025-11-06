import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/medmal_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/language_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import 'payment_response_screen.dart';

class MedmalPaymentScreen extends StatefulWidget {
  const MedmalPaymentScreen({super.key});

  @override
  State<MedmalPaymentScreen> createState() => _MedmalPaymentScreenState();
}

class _MedmalPaymentScreenState extends State<MedmalPaymentScreen> {
  String? _selectedPaymentMethod;
  bool _termsAccepted = false;
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, MedmalProvider, AuthProvider>(
      builder: (context, languageProvider, medmalProvider, authProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              title: const Text('Payment Gateway'),
              leading: IconButton(
                icon: Icon(RtlHelper.getRtlIcon(context, Icons.arrow_back_ios, Icons.arrow_forward_ios)),
                onPressed: () => NavigationHelper.safePop(context, fallbackRoute: '/medmal-review'),
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
                children: [
                  // Quote Information
                  _buildQuoteInfoCard(context, medmalProvider),

                  const SizedBox(height: 24),

                  // Payment Method Selection
                  _buildPaymentMethodSection(context),

                  const SizedBox(height: 24),

                  // Terms Checkbox
                  CheckboxListTile(
                    title: const Text('I agree to policy terms and conditions'),
                    value: _termsAccepted,
                    onChanged: (bool? value) {
                      setState(() {
                        _termsAccepted = value ?? false;
                      });
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                  ),

                  const SizedBox(height: 32),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => NavigationHelper.safePop(
                            context,
                            fallbackRoute: '/medmal-review',
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: const Text('Previous'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isProcessing || _selectedPaymentMethod == null || !_termsAccepted
                              ? null
                              : () {
                                  _proceedToPay(context, medmalProvider);
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.background,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: _isProcessing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.background),
                                  ),
                                )
                              : const Text('Proceed to Pay'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuoteInfoCard(BuildContext context, MedmalProvider medmalProvider) {
    final premiumData = medmalProvider.premiumData;
    final details = medmalProvider.details;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long,
            size: 48,
            color: AppColors.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'Quotation Details',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(height: 24),
          _buildQuoteRow('Quotation Number', premiumData?.proposalNo ?? '-'),
          const Divider(height: 12),
          _buildQuoteRow('Insured Name', details?.insuredDetails?.nameEng ?? '-'),
          const Divider(height: 12),
          _buildQuoteRow(
            'Premium (SAR)',
            premiumData != null
                ? '${(premiumData.totalIncludingVat ?? 0.0).toStringAsFixed(2)}'
                : '-',
            isAmount: true,
          ),
        ],
      ),
    );
  }

  Widget _buildQuoteRow(String label, String value, {bool isAmount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: isAmount ? FontWeight.w600 : FontWeight.w400,
            color: isAmount ? AppColors.primary : AppColors.textPrimary,
            fontSize: isAmount ? 18 : 14,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Payment Method',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),

          _buildPaymentOption(
            context,
            'MADA',
            Icons.credit_card,
            'mada',
          ),
          const SizedBox(height: 12),

          _buildPaymentOption(
            context,
            'Visa / MasterCard',
            Icons.credit_card_outlined,
            'visa_mastercard',
          ),
          const SizedBox(height: 12),

          _buildPaymentOption(
            context,
            'Apple Pay',
            Icons.apple,
            'apple_pay',
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(
    BuildContext context,
    String title,
    IconData icon,
    String value,
  ) {
    final isSelected = _selectedPaymentMethod == value;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = value;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withOpacity(0.1) : AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
              size: 28,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: AppColors.primary,
              ),
          ],
        ),
      ),
    );
  }

  void _proceedToPay(BuildContext context, MedmalProvider medmalProvider) async {
    setState(() {
      _isProcessing = true;
    });

    try {
      // TODO: Implement actual payment processing with APS or mock payment
      // For now, simulate payment success
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        context.go('/payment-response?success=true');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }
}


