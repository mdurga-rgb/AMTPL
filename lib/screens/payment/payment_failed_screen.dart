import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/policies_provider.dart';
import '../../config/theme.dart';
import '../widgets/language_toggle_button.dart';
import '../../widgets/currency_symbol_widget.dart';
import 'package:easy_localization/easy_localization.dart';
class PaymentFailedScreen extends StatelessWidget {
  final Map<String, dynamic>? formData;
  const PaymentFailedScreen({
    super.key,
    this.formData,
  });
  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, ThemeProvider>(
      builder: (context, languageProvider, themeProvider, child) {
        final paymentReferenceNumber = formData?['merchantReference']?.toString() ?? '';
        final transactionId = formData?['transactionId']?.toString() ?? '';
        final amount = formData?['amount']?.toString() ?? '';
        final paymentStatus = formData?['paymentStatus']?.toString() ??
                            formData?['errorMessage']?.toString() ??
                            'Error'.tr();
        final errorMessage = formData?['errorMessage']?.toString() ?? 'Try Again'.tr();
        String formattedPremium = 'N/A';
        if (amount.isNotEmpty) {
          try {
            final amountValue = double.parse(amount);
            formattedPremium = amountValue.toStringAsFixed(2);
          } catch (e) {
            formattedPremium = amount;
          }
        }
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              automaticallyImplyLeading: false,
              actions: const [LanguageToggleButton()],
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.error.withOpacity(0.15),
                      ),
                      child: Icon(
                        Icons.error_outline,
                        size: 50,
                        color: AppColors.error,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Error'.tr(),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.error,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      errorMessage,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.border.withOpacity(0.5),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildMandatoryField(
                            context,
                            'Payment Reference Number'.tr(),
                            paymentReferenceNumber.isNotEmpty ? paymentReferenceNumber : 'N/A'.tr(),
                            Icons.receipt,
                            isCopyable: paymentReferenceNumber.isNotEmpty,
                            onCopy: paymentReferenceNumber.isNotEmpty
                                ? () {
                                    Clipboard.setData(
                                      ClipboardData(text: paymentReferenceNumber),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Copied to clipboard'.tr(),
                                        ),
                                        duration: const Duration(seconds: 2),
                                        backgroundColor: AppColors.success,
                                      ),
                                    );
                                  }
                                : null,
                          ),
                          const SizedBox(height: 20),
                          _buildPremiumField(
                            context,
                            'Premium'.tr(),
                            formattedPremium,
                          ),
                          const SizedBox(height: 20),
                          _buildMandatoryField(
                            context,
                            'Transaction ID'.tr(),
                            transactionId.isNotEmpty ? transactionId : 'N/A'.tr(),
                            Icons.confirmation_number,
                            isCopyable: transactionId.isNotEmpty,
                            onCopy: transactionId.isNotEmpty
                                ? () {
                                    Clipboard.setData(
                                      ClipboardData(text: transactionId),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Copied to clipboard'.tr(),
                                        ),
                                        duration: const Duration(seconds: 2),
                                        backgroundColor: AppColors.success,
                                      ),
                                    );
                                  }
                                : null,
                          ),
                          const SizedBox(height: 20),
                          _buildMandatoryField(
                            context,
                            'Payment Status'.tr(),
                            paymentStatus,
                            Icons.payment,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          final authProvider = Provider.of<AuthProvider>(context, listen: false);
                          final policiesProvider = Provider.of<PoliciesProvider>(context, listen: false);
                          if (authProvider.currentUser?.identityNo != null) {
                            await policiesProvider.fetchPolicies(
                              authProvider.currentUser!.identityNo!,
                            );
                          }
                          if (context.mounted) {
                            context.go('/policies');
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'View Policy'.tr(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {
                          context.go('/dashboard');
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: BorderSide(color: AppColors.primary, width: 1.5),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Go to Dashboard'.tr(),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildPremiumField(
    BuildContext context,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CurrencySymbolWidget(
          height: 20,
          color: AppColors.primary,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const CurrencySymbolWidget(
                    height: 15,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      value,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            fontSize: 15,
                          ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildMandatoryField(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    bool isCopyable = false,
    VoidCallback? onCopy,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            fontFamily: isCopyable ? 'monospace' : null,
                            fontSize: 15,
                          ),
                    ),
                  ),
                  if (isCopyable && onCopy != null) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: onCopy,
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          Icons.copy,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}