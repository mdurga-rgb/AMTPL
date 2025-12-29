import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/medmal_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../widgets/language_toggle_button.dart';
import '../models/medmal_premium_response.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
class MedmalPremiumScreen extends StatefulWidget {
  const MedmalPremiumScreen({super.key});
  @override
  State<MedmalPremiumScreen> createState() => _MedmalPremiumScreenState();
}
class _MedmalPremiumScreenState extends State<MedmalPremiumScreen> {
  final _promoCodeController = TextEditingController();
  bool _isPromoApplied = false;
  final bool _isLoading = false;
  bool _isApplyingPromo = false;
  bool _isRemovingPromo = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initializePromoCodeState();
      }
    });
  }
  @override
  void dispose() {
    _promoCodeController.dispose();
    super.dispose();
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (mounted) {
      _syncPromoCodeState();
    }
  }
  void _initializePromoCodeState() {
    if (!mounted) return;
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    final providerPromoCode = medmalProvider.promoCode ?? '';
    final premiumData = medmalProvider.premiumData;
    if (_promoCodeController.text != providerPromoCode) {
      _promoCodeController.text = providerPromoCode;
    }
    final isPromoApplied = providerPromoCode.isNotEmpty &&
        premiumData != null &&
        premiumData.promoDiscountAmount != null &&
        premiumData.promoDiscountAmount! > 0;
    if (_isPromoApplied != isPromoApplied) {
      setState(() {
        _isPromoApplied = isPromoApplied;
      });
      AppLogger.d('🔄 [PREMIUM_SCREEN] Promo code state initialized: applied=$isPromoApplied, code=$providerPromoCode, discount=${premiumData?.promoDiscountAmount}');
    }
  }
  void _syncPromoCodeState() {
    if (!mounted) return;
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    final providerPromoCode = medmalProvider.promoCode ?? '';
    final premiumData = medmalProvider.premiumData;
    if (_promoCodeController.text != providerPromoCode) {
      _promoCodeController.text = providerPromoCode;
    }
    final isPromoApplied = providerPromoCode.isNotEmpty &&
        premiumData != null &&
        premiumData.promoDiscountAmount != null &&
        premiumData.promoDiscountAmount! > 0;
    if (_isPromoApplied != isPromoApplied) {
      setState(() {
        _isPromoApplied = isPromoApplied;
      });
      AppLogger.d('🔄 [PREMIUM_SCREEN] Promo code state synced: applied=$isPromoApplied, code=$providerPromoCode, discount=${premiumData?.promoDiscountAmount}');
    }
  }
  Future<void> _applyPromoCode() async {
    final promoCode = _promoCodeController.text.trim();
    if (promoCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            Provider.of<LanguageProvider>(context, listen: false).language ==
                    'ar'
                ? 'Please enter a promo code'.tr()
                : 'Please enter a promo code',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    setState(() {
      _isApplyingPromo = true;
    });
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    medmalProvider.setPromoCode(promoCode);
    final success = await medmalProvider.fetchMedmalPremium(context: context);
    setState(() {
      _isApplyingPromo = false;
    });
    if (!mounted) return;
    if (success) {
      setState(() {
        _isPromoApplied = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            languageProvider.language == 'ar'
                ? 'Promo code applied successfully'.tr()
                : 'Promo code applied successfully',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      setState(() {
        _isPromoApplied = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            medmalProvider.errorMessage ??
                (languageProvider.language == 'ar'
                    ? 'Failed to apply promo code'.tr()
                    : 'Failed to apply promo code'),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  Future<void> _removePromoCode() async {
    setState(() {
      _isRemovingPromo = true;
    });
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final success = await medmalProvider.removePromoCode(context: context);
    setState(() {
      _isRemovingPromo = false;
      _isPromoApplied = false;
      _promoCodeController.clear();
    });
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            languageProvider.language == 'ar'
                ? 'Promo code removed successfully'.tr()
                : 'Promo code removed successfully',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            medmalProvider.errorMessage ??
                (languageProvider.language == 'ar'
                    ? 'Failed to remove promo code'.tr()
                    : 'Failed to remove promo code'),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  void _showPremiumBreakdown() {
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    final premiumData = medmalProvider.premiumData;
    final grossAmount = premiumData?.grossAmount ?? premiumData?.grossPremium ?? 0.0;
    final ncdAmount = premiumData?.ncdAmount ?? 0.0;
    final ncdPercentage = premiumData?.ncdPercentage ?? 0.0;
    final promoDiscountAmount = premiumData?.promoDiscountAmount ?? 0.0;
    final promoDiscountPercentage = premiumData?.promoDiscountPer;
    final userDiscountAmount = premiumData?.userDiscountAmount ?? 0.0;
    final ageLoadingAmount = premiumData?.ageLoadingAmount ?? 0.0;
    final totalExcludingVat = premiumData?.amountExcVat ?? premiumData?.totalExcludingVat ?? 0.0;
    final vatAmount = premiumData?.vatAmount ?? 0.0;
    final vatPercentage = premiumData?.vatPercentage ?? 15.0;
    final totalIncludingVat = premiumData?.totalIncludingVat ?? 0.0;
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Premium Breakdown'.tr()),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Basic Premium (Gross): SAR ${grossAmount.toStringAsFixed(2)}'.tr(),
                ),
                if (ncdAmount > 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    'NCD Amount (${ncdPercentage.toInt() ?? 0}%): SAR ${ncdAmount.toStringAsFixed(2)}',
                  ),
                ],
                if (promoDiscountAmount > 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    promoDiscountPercentage != null
                        ? 'Promo Code Discount (${promoDiscountPercentage.toStringAsFixed(0)}%): SAR ${promoDiscountAmount.toStringAsFixed(2)}'
                        : 'Promo Code Discount: SAR ${promoDiscountAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: AppColors.success,
                    ),
                  ),
                ],
                if (userDiscountAmount > 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    'User Discount: SAR ${userDiscountAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: AppColors.success,
                    ),
                  ),
                ],
                if (ageLoadingAmount > 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Age Loading: SAR ${ageLoadingAmount.toStringAsFixed(2)}',
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Total Premium (excluding VAT): SAR ${totalExcludingVat.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Value-Added Tax (${vatPercentage.toInt()}%): SAR ${vatAmount.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Total Premium: SAR ${totalIncludingVat.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ).copyWith(color: AppColors.primary),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Close'.tr()),
              ),
            ],
          ),
    );
  }
  void _handleNext() {
    if (_isLoading) return;
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    if (medmalProvider.details == null || medmalProvider.details!.insuredDetails == null) {
      AppLogger.d('❌ [MEDMAL_PREMIUM_SCREEN] Details not available, cannot proceed');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Insured details not found. Please go back and try again.'.tr(),
          ),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 5),
        ),
      );
      return;
    }
    AppLogger.d('✅ [MEDMAL_PREMIUM_SCREEN] Details already available, navigating to insured info...');
    context.go('/medmal-insured-info');
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, MedmalProvider>(
      builder: (
        context,
        languageProvider,
        themeProvider,
        medmalProvider,
        child,
      ) {
        final premiumData = medmalProvider.premiumData;
        final totalExcludingVat = premiumData?.amountExcVat ?? premiumData?.totalExcludingVat ?? 0.0;
        final vatPercentage = premiumData?.vatPercentage ?? 15.0;
        final vatAmount = premiumData?.vatAmount ?? 0.0;
        final totalIncludingVat = premiumData?.totalIncludingVat ?? 0.0;
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              title: Text('Premium Information'.tr()),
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
                      fallbackRoute: '/medmal',
                    ),
              ),
              actions: [LanguageToggleButton()],
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                      context,
                    ),
                    children: [
                      Container(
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
                              Icons.medical_services,
                              size: 48,
                              color: themeProvider.primaryColor,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Medical Malpractice Insurance',
                              style: Theme.of(
                                context,
                              ).textTheme.headlineSmall?.copyWith(
                                color: themeProvider.primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Premium Information in SAR',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(color: AppColors.textSecondary),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      if (premiumData != null &&
                          (premiumData.mandatoryCovers != null ||
                              premiumData.additionalCovers != null))
                        _buildCoversSection(
                          context,
                          languageProvider,
                          premiumData,
                        ),
                      if (premiumData != null &&
                          (premiumData.mandatoryCovers != null ||
                              premiumData.additionalCovers != null))
                        const SizedBox(height: 32),
                      Container(
                        width: double.infinity,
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
                          children: [
                            _buildPremiumRow(
                              'Total Premium (Excluding VAT)',
                              'SAR ${totalExcludingVat.toStringAsFixed(2)}',
                              false,
                            ),
                            const Divider(height: 24),
                            _buildPremiumRow(
                              'Value Added Tax',
                              'SAR ${vatAmount.toStringAsFixed(2)} (${vatPercentage.toInt()}%)',
                              false,
                            ),
                            const Divider(height: 24),
                            _buildPremiumRow(
                              'Total Premium Including VAT',
                              'SAR ${totalIncludingVat.toStringAsFixed(2)}',
                              true,
                            ),
                            const SizedBox(height: 20),
                            Align(
                              alignment: Alignment.centerRight,
                              child: GestureDetector(
                                onTap: _showPremiumBreakdown,
                                child: Text(
                                  'Premium Breakdown',
                                  style: TextStyle(
                                    color: AppColors.success,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      Container(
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
                              'Promo Code',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _promoCodeController,
                                    decoration: InputDecoration(
                                      hintText: 'Enter promo code'.tr(),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 12,
                                          ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton(
                                  onPressed:
                                      _isApplyingPromo ? null : _applyPromoCode,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: AppColors.background,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 12,
                                    ),
                                  ),
                                  child:
                                      _isApplyingPromo
                                          ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    AppColors.background,
                                                  ),
                                            ),
                                          )
                                          : Text('Apply'.tr()),
                                ),
                              ],
                            ),
                            if (_isPromoApplied) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.success),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: AppColors.success,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'Promo code applied successfully!',
                                        style: TextStyle(
                                          color: AppColors.success,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    TextButton(
                                      onPressed: _isRemovingPromo ? null : _removePromoCode,
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        minimumSize: const Size(0, 36),
                                      ),
                                      child: _isRemovingPromo
                                          ? SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                valueColor:
                                                    AlwaysStoppedAnimation<Color>(
                                                  AppColors.primary,
                                                ),
                                              ),
                                            )
                                          : Text(
                                              'Remove'.tr(),
                                              style: TextStyle(
                                                color: AppColors.primary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed:
                                  () => NavigationHelper.safePop(
                                    context,
                                    fallbackRoute: '/dashboard',
                                  ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                side: BorderSide(color: AppColors.primary),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              child: Text('Back'.tr()),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleNext,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.background,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                              ),
                              child:
                                  _isLoading
                                      ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                AppColors.background,
                                              ),
                                        ),
                                      )
                                      : Text('Next'.tr()),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildPremiumRow(String label, String value, bool isTotal) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          flex: 2,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.w500,
              color: isTotal ? AppColors.primary : AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          flex: 2,
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: isTotal ? AppColors.primary : AppColors.textPrimary,
            ),
            textAlign: TextAlign.end,
            overflow: TextOverflow.visible,
            maxLines: 2,
          ),
        ),
      ],
    );
  }
  Widget _buildCoversSection(
    BuildContext context,
    LanguageProvider languageProvider,
    MedmalPremiumData premiumData,
  ) {
    final mandatoryCovers = premiumData.mandatoryCovers ?? [];
    final additionalCovers = premiumData.additionalCovers ?? [];
    final isArabic = languageProvider.currentLanguage == 'ar';
    if (mandatoryCovers.isEmpty && additionalCovers.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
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
          Text(
            'Cover Information',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          if (mandatoryCovers.isNotEmpty) ...[
            ...mandatoryCovers.asMap().entries.map((entry) {
              final index = entry.key;
              final cover = entry.value;
              final coverDescription =
                  isArabic
                      ? (cover['CoverDescriptionAr'.tr()]?.toString() ??
                          cover['CoverDescription'.tr()]?.toString() ??
                          '')
                      : (cover['CoverDescriptionEn'.tr()]?.toString() ??
                          cover['CoverDescription'.tr()]?.toString() ??
                          '');
              final totalPrice = cover['TotalPrice'.tr()]?.toDouble() ?? 0.0;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < mandatoryCovers.length - 1 ? 16 : 0,
                ),
                child: _buildCoverItem(
                  context,
                  '${index + 1}. $coverDescription',
                  totalPrice,
                ),
              );
            }),
          ],
          if (additionalCovers.isNotEmpty) ...[
            if (mandatoryCovers.isNotEmpty) ...[
              const Divider(height: 32),
              Text(
                'Additional Covers',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
            ],
            ...additionalCovers.asMap().entries.map((entry) {
              final index = entry.key;
              final cover = entry.value;
              final coverDescription =
                  isArabic
                      ? (cover['CoverDescriptionAr'.tr()]?.toString() ??
                          cover['CoverDescription'.tr()]?.toString() ??
                          '')
                      : (cover['CoverDescriptionEn'.tr()]?.toString() ??
                          cover['CoverDescription'.tr()]?.toString() ??
                          '');
              final totalPrice = cover['TotalPrice'.tr()]?.toDouble() ?? 0.0;
              final coverNumber = mandatoryCovers.length + index + 1;
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index < additionalCovers.length - 1 ? 16 : 0,
                ),
                child: _buildCoverItem(
                  context,
                  '$coverNumber. $coverDescription',
                  totalPrice,
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
  Widget _buildCoverItem(
    BuildContext context,
    String description,
    double price,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Text(
          'SAR ${price.toStringAsFixed(2)}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}