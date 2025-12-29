import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../core/utils/app_logger.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/medmal_provider.dart';
import '../core/providers/language_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../widgets/language_toggle_button.dart';
import '../widgets/currency_symbol_widget.dart';
import 'package:easy_localization/easy_localization.dart';
class MedmalPaymentScreen extends StatefulWidget {
  const MedmalPaymentScreen({super.key});
  @override
  State<MedmalPaymentScreen> createState() => _MedmalPaymentScreenState();
}
class _MedmalPaymentScreenState extends State<MedmalPaymentScreen> {
  final TextEditingController _premiumAmountController = TextEditingController();
  double? _lastPremiumAmount;
  @override
  void dispose() {
    _premiumAmountController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, MedmalProvider>(
      builder: (ctx, languageProvider, medmalProvider, _) {
        final details = medmalProvider.details;
        final premiumData = medmalProvider.premiumData;
        AppLogger.d('🔍 [MEDMAL_PAYMENT] ========== Build called ==========');
        AppLogger.d('🔍 [MEDMAL_PAYMENT] Details: ${details != null ? "Available" : "NULL"}');
        AppLogger.d('🔍 [MEDMAL_PAYMENT] Premium Data: ${premiumData != null ? "Available" : "NULL"}');
        if (premiumData != null) {
          final premiumAmount = premiumData.totalIncludingVat ?? 0.0;
          AppLogger.d('💰 [MEDMAL_PAYMENT] Premium Amount from data: $premiumAmount');
          AppLogger.d('💰 [MEDMAL_PAYMENT] Last Premium Amount: $_lastPremiumAmount');
          AppLogger.d('💰 [MEDMAL_PAYMENT] Controller current text: "${_premiumAmountController.text}"');
          if (_lastPremiumAmount != premiumAmount) {
            AppLogger.d('✅ [MEDMAL_PAYMENT] Amount changed, updating controller...');
            _lastPremiumAmount = premiumAmount;
            final formattedAmount = premiumAmount == premiumAmount.truncateToDouble()
                ? premiumAmount.toInt().toString()
                : premiumAmount.toStringAsFixed(2);
            AppLogger.d('💰 [MEDMAL_PAYMENT] Formatted amount: "$formattedAmount"');
            AppLogger.d('💰 [MEDMAL_PAYMENT] Controller text before update: "${_premiumAmountController.text}"');
            if (_premiumAmountController.text != formattedAmount) {
              _premiumAmountController.text = formattedAmount;
              AppLogger.d('✅ [MEDMAL_PAYMENT] Controller text updated to: "${_premiumAmountController.text}"');
            } else {
              AppLogger.d('⚠️ [MEDMAL_PAYMENT] Controller text already matches formatted amount, skipping update');
            }
          } else {
            AppLogger.d('ℹ️ [MEDMAL_PAYMENT] Amount unchanged, skipping update');
          }
        } else {
          AppLogger.d('⚠️ [MEDMAL_PAYMENT] Premium data is NULL, cannot set amount');
        }
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            appBar: AppBar(
              title: Text('Payment Gateway'.tr()),
              leading: IconButton(
                icon: Icon(
                  RtlHelper.getRtlIcon(
                    context,
                    Icons.arrow_back_ios,
                    Icons.arrow_forward_ios,
                  ),
                ),
                onPressed:
                    () => NavigationHelper.safePop(
                      context,
                      fallbackRoute: '/medmal-review',
                    ),
              ),
              actions: [LanguageToggleButton()],
            ),
            body: SafeArea(
              bottom: true,
              child:
                  details == null || premiumData == null
                      ? Center(child: Text('No details available'.tr()))
                      : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildInfoCard(
                              context,
                              'Quotation Number',
                              medmalProvider.quotationNumber ?? 'N/A',
                            ),
                            const SizedBox(height: 16),
                            _buildInfoCard(
                              context,
                              'Name',
                              languageProvider.isArabic
                                  ? (details.insuredDetails?.nameAr ??
                                      details.insuredDetails?.nameEng ??
                                      '-')
                                  : (details.insuredDetails?.nameEng ??
                                      details.insuredDetails?.nameAr ??
                                      '-'),
                            ),
                            const SizedBox(height: 16),
                            Builder(
                              builder: (context) {
                                AppLogger.d('🔍 [MEDMAL_PAYMENT] TextFormField building with controller text: "${_premiumAmountController.text}"');
                                return TextFormField(
                                  controller: _premiumAmountController,
                                  readOnly: true,
                                  keyboardType: const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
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
                                );
                              },
                            ),
                            const SizedBox(height: 24),
                            _buildPaymentMethodSection(
                              context,
                              medmalProvider,
                              languageProvider,
                            ),
                            const SizedBox(height: 24),
                            _buildTermsCheckbox(context, medmalProvider),
                            const SizedBox(height: 32),
                            _buildProceedButton(context, medmalProvider),
                          ],
                        ),
                      ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildInfoCard(BuildContext context, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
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
  Widget _buildPaymentMethodGrid(
    BuildContext context,
    MedmalProvider medmalProvider,
    bool isArabic,
  ) {
    final paymentMethods = [
      {
        'id': 'VISA',
        'name': 'Visa',
        'logo': 'assets/paymentlogos/1.png',
        'icon': Icons.credit_card,
      },
      {
        'id': 'MASTERCARD',
        'name': 'MasterCard',
        'logo': 'assets/paymentlogos/2.png',
        'icon': Icons.credit_card,
      },
      {
        'id': 'MADA',
        'name': 'MADA',
        'logo': 'assets/paymentlogos/4.png',
        'icon': Icons.credit_card,
      },
      {
        'id': 'TABBY',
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
      {
        'id': 'INVOICE',
        'name': 'Invoice',
        'logo': 'assets/paymentlogos/3.png',
        'icon': Icons.receipt,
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
        final isSelected = medmalProvider.selectedPaymentMethod == method['id'];
        return GestureDetector(
          onTap: () {
            medmalProvider.setSelectedPaymentMethod(method['id'] as String);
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
                  method['name'] as String,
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
  Widget _buildPaymentMethodSection(
    BuildContext context,
    MedmalProvider medmalProvider,
    LanguageProvider languageProvider,
  ) {
    final isArabic = languageProvider.language == 'ar';
    return Container(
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
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          _buildPaymentMethodGrid(context, medmalProvider, isArabic),
        ],
      ),
    );
  }
  Widget _buildTermsCheckbox(
    BuildContext context,
    MedmalProvider medmalProvider,
  ) {
    return CheckboxListTile(
      title: Text('I agree to Policy, Terms and Conditions'.tr()),
      value: medmalProvider.paymentTermsAgreed,
      onChanged: (bool? value) {
        if (value != null) {
          medmalProvider.setPaymentTermsAgreed(value);
        }
      },
      controlAffinity: ListTileControlAffinity.leading,
      activeColor: AppColors.primary,
      contentPadding: EdgeInsets.zero,
    );
  }
  Widget _buildProceedButton(
    BuildContext context,
    MedmalProvider medmalProvider,
  ) {
    final isEnabled =
        medmalProvider.selectedPaymentMethod != null &&
        medmalProvider.paymentTermsAgreed;
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + MediaQuery.of(context).viewPadding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed:
              isEnabled
                  ? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Payment gateway integration coming soon',
                        ),
                      ),
                    );
                  }
                  : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.background,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: Text('Proceed to Pay'.tr()),
        ),
      ),
    );
  }
}