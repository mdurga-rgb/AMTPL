import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/policies_provider.dart';
import '../../core/providers/proposals_provider.dart';
import '../../config/theme.dart';
import '../../core/utils/app_logger.dart';
import '../widgets/language_toggle_button.dart';
import '../../widgets/currency_symbol_widget.dart';
import 'package:easy_localization/easy_localization.dart';
class PaymentSuccessScreen extends StatelessWidget {
  final Map<String, dynamic>? paymentData;
  const PaymentSuccessScreen({super.key, this.paymentData});
  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, ThemeProvider>(
      builder: (context, languageProvider, themeProvider, child) {
        final paymentReferenceNumber =
            paymentData?['merchantReference']?.toString() ?? '';
        final transactionId = paymentData?['transactionId']?.toString() ?? '';
        final amount = paymentData?['amount']?.toString() ?? '';
        final paymentStatus =
            (paymentData?['paymentStatus']?.toString() ?? '').trim();
        final statusDesc =
            paymentData?['statusDesc']?.toString() ??
            'Your payment done successfully'.tr();
        final statusDescAr = paymentData?['statusDescAr']?.toString();
        final paymentType = paymentData?['type']?.toString() ?? '';
        final paymentLob = paymentData?['lob']?.toString() ?? '';
        if (paymentType.toLowerCase() == 'endorsement') {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            final authProvider = Provider.of<AuthProvider>(
              context,
              listen: false,
            );
            final policiesProvider = Provider.of<PoliciesProvider>(
              context,
              listen: false,
            );
            final languageProvider = Provider.of<LanguageProvider>(
              context,
              listen: false,
            );
            if (authProvider.currentUser?.identityNo != null) {
              AppLogger.d('Refreshing policies after endorsement payment');
              await policiesProvider.fetchPolicies(
                authProvider.currentUser!.identityNo!,
                regNo: authProvider.regNo,
                language: languageProvider.currentLanguage,
              );
            } else {
              AppLogger.w('Cannot refresh policies - identityNo is null');
            }
          });
        }
        if (paymentType.toLowerCase() == 'quote' ||
            paymentType.toLowerCase() == 'quotation') {
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            final authProvider = Provider.of<AuthProvider>(
              context,
              listen: false,
            );
            final policiesProvider = Provider.of<PoliciesProvider>(
              context,
              listen: false,
            );
            final proposalsProvider = Provider.of<ProposalsProvider>(
              context,
              listen: false,
            );
            final languageProvider = Provider.of<LanguageProvider>(
              context,
              listen: false,
            );
            if (authProvider.currentUser?.identityNo != null &&
                authProvider.regNo != null) {
              AppLogger.d('Refreshing after Quote payment (LOB: $paymentLob)');
              await policiesProvider.fetchPolicies(
                authProvider.currentUser!.identityNo!,
                regNo: authProvider.regNo,
                language: languageProvider.currentLanguage,
              );
              if (paymentLob.toLowerCase() == 'medical') {
                AppLogger.d('Refreshing Medical quotations after payment');
                await proposalsProvider.fetchMedicalQuotations(
                  authProvider.regNo!,
                  language: languageProvider.currentLanguage,
                );
              }
            } else {
              AppLogger.w('Cannot refresh policies/quotations - missing identityNo or regNo');
            }
          });
        }
        final normalizedPaymentStatus = paymentStatus.toLowerCase();
        if (normalizedPaymentStatus != 'success'.tr()) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final errorMessage =
                statusDesc.isNotEmpty ? statusDesc : 'Error'.tr();
            final formData = {
              'errorMessage': errorMessage,
              'merchantReference': paymentReferenceNumber,
              'transactionId': transactionId,
              'paymentStatus':
                  paymentStatus.isNotEmpty ? paymentStatus : 'Failed',
              'amount': amount,
            };
            context.pushReplacement('/payment-failed', extra: formData);
          });
          return const SizedBox.shrink();
        }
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.success.withOpacity(0.15),
                      ),
                      child: Icon(
                        Icons.check_circle,
                        size: 50,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Success'.tr(),
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      statusDesc,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (statusDescAr != null && statusDescAr.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        statusDescAr,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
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
                            paymentReferenceNumber.isNotEmpty
                                ? paymentReferenceNumber
                                : 'N/A'.tr(),
                            Icons.receipt,
                            isCopyable: paymentReferenceNumber.isNotEmpty,
                            onCopy:
                                paymentReferenceNumber.isNotEmpty
                                    ? () {
                                      Clipboard.setData(
                                        ClipboardData(
                                          text: paymentReferenceNumber,
                                        ),
                                      );
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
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
                            'Premium'.tr(),
                            formattedPremium,
                            Icons.attach_money,
                            iconWidget: CurrencySymbolWidget(
                              height: 20,
                              color: AppColors.primary,
                            ),
                            valueWidget: Row(
                              children: [
                                CurrencySymbolWidget(
                                  height: 15,
                                  color: AppColors.textPrimary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  formattedPremium,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildMandatoryField(
                            context,
                            'Transaction ID'.tr(),
                            transactionId.isNotEmpty
                                ? transactionId
                                : 'N/A'.tr(),
                            Icons.confirmation_number,
                            isCopyable: transactionId.isNotEmpty,
                            onCopy:
                                transactionId.isNotEmpty
                                    ? () {
                                      Clipboard.setData(
                                        ClipboardData(text: transactionId),
                                      );
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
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
                          final authProvider = Provider.of<AuthProvider>(
                            context,
                            listen: false,
                          );
                          final policiesProvider =
                              Provider.of<PoliciesProvider>(
                                context,
                                listen: false,
                              );
                          if (authProvider.currentUser?.identityNo != null) {
                            await policiesProvider.fetchPolicies(
                              authProvider.currentUser!.identityNo!,
                              regNo: authProvider.regNo,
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
                          side: BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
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
  Widget _buildMandatoryField(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    Widget? iconWidget,
    Widget? valueWidget,
    bool isCopyable = false,
    VoidCallback? onCopy,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        iconWidget ?? Icon(icon, color: AppColors.primary, size: 20),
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
                    child: valueWidget ?? Text(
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