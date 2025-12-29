import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/travel_provider.dart';
import '../config/theme.dart';
import '../core/utils/navigation_helper.dart';
import '../core/utils/currency_formatter.dart';
import '../widgets/language_toggle_button.dart';
import '../models/travel_premium_response.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
class TravelPremiumScreen extends StatefulWidget {
  const TravelPremiumScreen({super.key});
  @override
  State<TravelPremiumScreen> createState() => _TravelPremiumScreenState();
}
class _TravelPremiumScreenState extends State<TravelPremiumScreen> {
  final _promoCodeController = TextEditingController();
  bool _isApplyingPromo = false;
  bool _isPromoApplied = false;
  bool _isCancellingPromo = false;
  double? _previousPremiumAmount;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final travelProvider = Provider.of<TravelProvider>(
        context,
        listen: false,
      );
      if (travelProvider.promoCode != null &&
          travelProvider.promoCode!.isNotEmpty &&
          travelProvider.premiumData != null) {
        bool hasPromoDiscount = false;
        final premiumDetails = travelProvider.premiumData!.premiumDetails;
        if (premiumDetails != null) {
          final promoDiscAmount = premiumDetails.promoDiscountAmount ?? 0.0;
          final promoDiscPer = premiumDetails.promoDiscountPer ?? 0.0;
          hasPromoDiscount = promoDiscAmount > 0 || promoDiscPer > 0;
        } else {
          final mandatoryCovers =
              travelProvider.premiumData!.mandatoryCoversInfo ?? [];
          for (final cover in mandatoryCovers) {
            final promoDiscAmount = _parseCoverNumber(
              cover['PromoDiscountAmount'] ?? cover['Promo_Discount_Amount'],
            );
            final promoDiscPer = _parseCoverNumber(
              cover['PromoDiscountPer'] ?? cover['Promo_Discount_Per'],
            );
            if (promoDiscAmount > 0 || promoDiscPer > 0) {
              hasPromoDiscount = true;
              break;
            }
          }
        }
        if (hasPromoDiscount) {
          setState(() {
            _isPromoApplied = true;
            _promoCodeController.text = travelProvider.promoCode!;
          });
        }
      }
    });
  }
  @override
  void dispose() {
    _promoCodeController.dispose();
    super.dispose();
  }
  double _parseCoverNumber(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
  Future<void> _cancelPromoCode() async {
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final regNo = authProvider.regNo;
    final iqamaNo = authProvider.iqamaNo;
    if (regNo == null || iqamaNo == null) {
      return;
    }
    setState(() {
      _isCancellingPromo = true;
    });
    travelProvider.setPromoCode(null);
    final success = await travelProvider.fetchTravelPremium(
      regNo: regNo,
      insuredIdNo: iqamaNo,
      proposalNo: null,
    );
    if (!mounted) return;
    setState(() {
      _isCancellingPromo = false;
      _isPromoApplied = false;
      _previousPremiumAmount = null;
      _promoCodeController.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Promo code cancelled successfully'.tr()),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              travelProvider.premiumErrorMessage ??
                  'Failed to recalculate premium'.tr(),
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    });
  }
  double _calculateNetPremium(TravelPremiumResponse premiumData) {
    if (premiumData.premiumDetails != null) {
      return premiumData.premiumDetails!.totalAmount ?? 0.0;
    }
    final mandatoryCovers = premiumData.mandatoryCoversInfo ?? [];
    double basicPremium = 0.0;
    double totalUserDiscountAmount = 0.0;
    double totalPromoDiscountAmount = 0.0;
    double totalVatAmount = 0.0;
    for (final cover in mandatoryCovers) {
      basicPremium += _parseCoverNumber(cover['TotalPrice']);
      totalUserDiscountAmount += _parseCoverNumber(
        cover['User_Discount_Amount'] ?? cover['UserDiscountAmount'],
      );
      totalPromoDiscountAmount += _parseCoverNumber(
        cover['PromoDiscountAmount'] ?? cover['Promo_Discount_Amount'],
      );
      totalVatAmount += _parseCoverNumber(cover['VatAmount']);
    }
    final premiumExcludingVat =
        basicPremium - totalUserDiscountAmount - totalPromoDiscountAmount;
    final netPremium = premiumExcludingVat + totalVatAmount;
    return netPremium;
  }
  Future<void> _applyPromoCode() async {
    final promoCode = _promoCodeController.text.trim();
    if (promoCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a promo code'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final regNo = authProvider.regNo;
    final iqamaNo = authProvider.iqamaNo;
    if (regNo == null || iqamaNo == null) {
      return;
    }
    if (travelProvider.premiumData != null) {
      _previousPremiumAmount = _calculateNetPremium(
        travelProvider.premiumData!,
      );
    }
    setState(() {
      _isApplyingPromo = true;
    });
    travelProvider.setPromoCode(promoCode);
    final success = await travelProvider.fetchTravelPremium(
      regNo: regNo,
      insuredIdNo: iqamaNo,
      proposalNo: null,
    );
    if (!mounted) return;
    bool promoCodeActuallyApplied = false;
    if (success && travelProvider.premiumData != null) {
      final premiumDetails = travelProvider.premiumData!.premiumDetails;
      if (premiumDetails != null) {
        final promoDiscAmount = premiumDetails.promoDiscountAmount ?? 0.0;
        final promoDiscPer = premiumDetails.promoDiscountPer ?? 0.0;
        if (promoDiscAmount > 0 || promoDiscPer > 0) {
          promoCodeActuallyApplied = true;
        }
      } else {
        final newPremium = _calculateNetPremium(travelProvider.premiumData!);
        final previousPremium = _previousPremiumAmount;
        if (previousPremium != null && (newPremium < previousPremium - 0.01)) {
          promoCodeActuallyApplied = true;
        } else if (previousPremium == null) {
          final mandatoryCovers =
              travelProvider.premiumData!.mandatoryCoversInfo ?? [];
          for (final cover in mandatoryCovers) {
            final promoDiscAmount = _parseCoverNumber(
              cover['PromoDiscountAmount'] ?? cover['Promo_Discount_Amount'],
            );
            final promoDiscPer = _parseCoverNumber(
              cover['PromoDiscountPer'] ?? cover['Promo_Discount_Per'],
            );
            if (promoDiscAmount > 0 || promoDiscPer > 0) {
              promoCodeActuallyApplied = true;
              break;
            }
          }
        }
      }
    }
    setState(() {
      _isApplyingPromo = false;
      _isPromoApplied = promoCodeActuallyApplied;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (promoCodeActuallyApplied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Promo code applied successfully'.tr()),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              travelProvider.premiumErrorMessage ??
                  'Failed to apply promo code'.tr(),
            ),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
        _promoCodeController.clear();
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, TravelProvider>(
      builder: (
        context,
        languageProvider,
        themeProvider,
        travelProvider,
        child,
      ) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              title: Text('Premium Info'.tr()),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  NavigationHelper.safePop(context, fallbackRoute: '/travel');
                },
              ),
              actions: [LanguageToggleButton()],
            ),
            body: SafeArea(
              bottom: true,
              child:
                  travelProvider.premiumData == null
                      ? (travelProvider.isLoadingPremium && !_isApplyingPromo
                          ? const Center(child: CircularProgressIndicator())
                          : _buildErrorState(
                            context,
                            languageProvider,
                            travelProvider,
                          ))
                      : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildPremiumInfoCard(
                              context,
                              languageProvider,
                              travelProvider.premiumData!,
                              travelProvider,
                            ),
                            const SizedBox(height: 24),
                            _buildPromoCodeSection(
                              context,
                              languageProvider,
                              travelProvider,
                            ),
                            const SizedBox(height: 24),
                            _buildCoversInfoCard(
                              context,
                              languageProvider,
                              travelProvider.premiumData!,
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
            ),
            bottomNavigationBar:
                travelProvider.isLoadingPremium ||
                        travelProvider.premiumData == null
                    ? null
                    : Container(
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
                          padding: EdgeInsets.only(
                            left: 16,
                            right: 16,
                            top: 16,
                            bottom:
                                16 + MediaQuery.of(context).viewPadding.bottom,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed:
                                      () => NavigationHelper.safePop(
                                        context,
                                        fallbackRoute: '/travel',
                                      ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    side: BorderSide(color: AppColors.primary),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    elevation: 2,
                                  ),
                                  child: Text(
                                    'Back'.tr(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                flex: 2,
                                child: ElevatedButton(
                                  onPressed: () {
                                    context.go('/travel-member-details');
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                    elevation: 4,
                                    shadowColor: AppColors.primary.withOpacity(
                                      0.4,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.arrow_forward, size: 24),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Continue'.tr(),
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
  Widget _buildErrorState(
    BuildContext context,
    LanguageProvider languageProvider,
    TravelProvider travelProvider,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              travelProvider.premiumErrorMessage ??
                  'Failed to load premium information'.tr(),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: AppColors.error),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed:
                  () => NavigationHelper.safePop(
                    context,
                    fallbackRoute: '/travel',
                  ),
              child: Text(
                languageProvider.language == 'ar'
                    ? 'Back'.tr()
                    : 'Go Back'.tr(),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildCoversInfoCard(
    BuildContext context,
    LanguageProvider languageProvider,
    TravelPremiumResponse premiumData,
  ) {
    final mandatoryCovers = premiumData.mandatoryCoversInfo ?? [];
    final isArabic = languageProvider.language == 'ar';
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
            'Covers Info'.tr(),
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (mandatoryCovers.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'No cover information available'.tr(),
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ...mandatoryCovers.map((cover) {
              final description =
                  isArabic
                      ? (cover['CoverDescriptionAr']?.toString() ??
                          cover['CoverDescriptionEn']?.toString() ??
                          '')
                      : (cover['CoverDescriptionEn']?.toString() ??
                          cover['CoverDescriptionAr']?.toString() ??
                          '');
              final sumInsured =
                  cover['SumInsured'.tr()]?.toDouble() ??
                  cover['SumInsured']?.toDouble();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        description,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (sumInsured != null && sumInsured > 0)
                      CurrencyFormatter.formatCurrencyWithImage(
                        sumInsured,
                        imageSize: 14.0,
                        textStyle: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                        spacing: 4.0,
                        context: context,
                      )
                    else
                      Text(
                        'N/A',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
  Widget _buildPriceRow(
    BuildContext context,
    String label,
    double amount, {
    bool isDiscount = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
        CurrencyFormatter.formatCurrencyWithImage(
          amount.abs(),
          imageSize: isTotal ? 16.0 : 14.0,
          textStyle: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color:
                isTotal
                    ? AppColors.primary
                    : isDiscount
                    ? AppColors.success
                    : AppColors.textPrimary,
          ),
          spacing: 4.0,
          context: context,
        ),
      ],
    );
  }
  Widget _buildPremiumInfoCard(
    BuildContext context,
    LanguageProvider languageProvider,
    TravelPremiumResponse premiumData,
    TravelProvider travelProvider,
  ) {
    final isArabic = languageProvider.language == 'ar';
    final premiumDetails = premiumData.premiumDetails;
    double basicPremium;
    double totalUserDiscountAmount;
    double totalUserDiscountPer;
    double totalPromoDiscountAmount;
    double totalPromoDiscountPer;
    double totalVatAmount;
    double totalVatPercentage;
    bool hasUserDiscount;
    bool hasPromoDiscount;
    double premiumExcludingVat;
    double netPremium;
    final mandatoryCovers = premiumData.mandatoryCoversInfo ?? [];
    if (premiumDetails != null) {
      AppLogger.d('📊 [TRAVEL_PREMIUM_SCREEN] Using PremiumDetails from API');
      basicPremium = premiumDetails.grossAmount ?? 0.0;
      totalUserDiscountAmount = premiumDetails.userDiscountAmount ?? 0.0;
      totalUserDiscountPer = premiumDetails.userDiscountPer ?? 0.0;
      totalPromoDiscountAmount = premiumDetails.promoDiscountAmount ?? 0.0;
      totalPromoDiscountPer = premiumDetails.promoDiscountPer ?? 0.0;
      totalVatAmount = premiumDetails.vatAmount ?? 0.0;
      totalVatPercentage = premiumDetails.vatPercentage ?? 15.0;
      hasUserDiscount =
          totalUserDiscountAmount > 0.0 || totalUserDiscountPer > 0.0;
      hasPromoDiscount =
          totalPromoDiscountAmount > 0.0 || totalPromoDiscountPer > 0.0;
      premiumExcludingVat = premiumDetails.amountExcVat ?? 0.0;
      netPremium = premiumDetails.totalAmount ?? 0.0;
    } else {
      AppLogger.d(
        '⚠️ [TRAVEL_PREMIUM_SCREEN] PremiumDetails not found, using fallback calculation',
      );
      basicPremium = 0.0;
      totalUserDiscountAmount = 0.0;
      totalUserDiscountPer = 0.0;
      totalPromoDiscountAmount = 0.0;
      totalPromoDiscountPer = 0.0;
      totalVatAmount = 0.0;
      totalVatPercentage = 15.0;
      hasUserDiscount = false;
      for (final cover in mandatoryCovers) {
        basicPremium += _parseCoverNumber(cover['TotalPrice']);
        final userDiscAmount = _parseCoverNumber(
          cover['User_Discount_Amount'] ?? cover['UserDiscountAmount'],
        );
        final userDiscPer = _parseCoverNumber(
          cover['User_Discount_Per'] ?? cover['UserDiscountPer'],
        );
        final promoDiscAmount = _parseCoverNumber(
          cover['PromoDiscountAmount'] ?? cover['Promo_Discount_Amount'],
        );
        final promoDiscPer = _parseCoverNumber(
          cover['PromoDiscountPer'] ?? cover['Promo_Discount_Per'],
        );
        final vatAmount = _parseCoverNumber(cover['VatAmount']);
        final vatPerRaw =
            cover['VatPer'] ?? cover['Vat_Per'] ?? cover['VATPer'];
        final vatPer = vatPerRaw != null ? _parseCoverNumber(vatPerRaw) : null;
        totalUserDiscountAmount += userDiscAmount;
        totalUserDiscountPer += userDiscPer;
        totalPromoDiscountAmount += promoDiscAmount;
        totalPromoDiscountPer += promoDiscPer;
        totalVatAmount += vatAmount;
        if (totalVatPercentage == 15.0 && vatPer != null) {
          totalVatPercentage = vatPer;
        }
        if (userDiscAmount > 0 || userDiscPer > 0) {
          hasUserDiscount = true;
        }
      }
      hasPromoDiscount =
          totalPromoDiscountAmount > 0.0 || totalPromoDiscountPer > 0.0;
      premiumExcludingVat =
          basicPremium - totalUserDiscountAmount - totalPromoDiscountAmount;
      netPremium = premiumExcludingVat + totalVatAmount;
    }
    final totalDiscountPercentage = totalUserDiscountPer.clamp(
      0.0,
      double.infinity,
    );
    travelProvider.setFinalPremiumAmount(netPremium);
    final travelFromDate = travelProvider.travelFromDate;
    final travelToDate = travelProvider.travelToDate;
    final travelDays =
        travelFromDate != null && travelToDate != null
            ? travelToDate.difference(travelFromDate).inDays + 1
            : 0;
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
            'Premium Info'.tr(),
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          if (premiumData.planName != null &&
              premiumData.planName!.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withOpacity(0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowLight,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                premiumData.planName!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          if (travelFromDate != null)
            _buildInfoRow(
              context,
              'Policy Effective Date'.tr(),
              '${travelFromDate.day}/${travelFromDate.month}/${travelFromDate.year}',
            ),
          if (travelFromDate != null) const SizedBox(height: 12),
          if (travelToDate != null)
            _buildInfoRow(
              context,
              'Policy Expiry Date'.tr(),
              '${travelToDate.day}/${travelToDate.month}/${travelToDate.year}',
            ),
          if (travelToDate != null) const SizedBox(height: 12),
          _buildInfoRow(context, 'Travel Days'.tr(), travelDays.toString()),
          const SizedBox(height: 12),
          _buildInfoRow(
            context,
            'Basic Premium'.tr(),
            basicPremium.toStringAsFixed(2),
            isAmount: true,
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            context,
            '${'Total Discount'.tr()} (${totalDiscountPercentage.toStringAsFixed(2)}%)',
            totalUserDiscountAmount.toStringAsFixed(2),
            isAmount: true,
          ),
          const SizedBox(height: 12),
          if (hasPromoDiscount) ...[
            _buildInfoRow(
              context,
              '${'Promo Code Discount'.tr()} (${totalPromoDiscountPer.toStringAsFixed(2)}%)',
              totalPromoDiscountAmount.toStringAsFixed(2),
              isAmount: true,
            ),
            const SizedBox(height: 12),
          ],
          _buildInfoRow(
            context,
            'Premium Excluding Value-Added Tax'.tr(),
            premiumExcludingVat.toStringAsFixed(2),
            isAmount: true,
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            context,
            '${'Value-Added Tax'.tr()} (${totalVatPercentage.toStringAsFixed(2)}%)',
            totalVatAmount.toStringAsFixed(2),
            isAmount: true,
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            context,
            'Net Premium'.tr(),
            netPremium.toStringAsFixed(2),
            isAmount: true,
            isTotal: true,
          ),
          const SizedBox(height: 20),
          _buildPremiumBreakdownAccordion(
            context,
            languageProvider,
            mandatoryCovers,
          ),
        ],
      ),
    );
  }
  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value, {
    bool isAmount = false,
    bool isTotal = false,
  }) {
    final displayValue = value.isEmpty ? '0.00' : value;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
        if (isAmount && isTotal)
          CurrencyFormatter.formatCurrencyWithImage(
            double.tryParse(displayValue) ?? 0.0,
            imageSize: 16.0,
            textStyle: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
            spacing: 4.0,
            context: context,
          )
        else if (isAmount)
          Text(
            displayValue,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          )
        else
          Text(
            displayValue,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
      ],
    );
  }
  Widget _buildPremiumBreakdownAccordion(
    BuildContext context,
    LanguageProvider languageProvider,
    List<Map<String, dynamic>> mandatoryCovers,
  ) {
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    final premiumDetails = travelProvider.premiumData?.premiumDetails;
    double basicPremiumTotal;
    double ageLoadingPerTotal;
    double ageLoadingAmountTotal;
    double totalAmountTotal;
    if (premiumDetails != null) {
      basicPremiumTotal = premiumDetails.grossAmount ?? 0.0;
      ageLoadingPerTotal = premiumDetails.ageloadingPer ?? 0.0;
      ageLoadingAmountTotal = premiumDetails.ageLoadingAmount ?? 0.0;
      totalAmountTotal = premiumDetails.totalAmount ?? 0.0;
    } else {
      basicPremiumTotal = 0.0;
      ageLoadingPerTotal = 0.0;
      ageLoadingAmountTotal = 0.0;
      totalAmountTotal = 0.0;
      for (final cover in mandatoryCovers) {
        basicPremiumTotal += (cover['TotalPrice'] as num?)?.toDouble() ?? 0.0;
        ageLoadingPerTotal +=
            (cover['AgeloadingPer'] as num?)?.toDouble() ?? 0.0;
        ageLoadingAmountTotal +=
            (cover['AgeLoadingAmount'] as num?)?.toDouble() ?? 0.0;
        totalAmountTotal += (cover['TotalPrice'] as num?)?.toDouble() ?? 0.0;
      }
    }
    return ExpansionTile(
      title: Text(
        'Premium Breakdown'.tr(),
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildBreakdownRow(
                context,
                'Basic Premium'.tr(),
                basicPremiumTotal.toStringAsFixed(2),
              ),
              const SizedBox(height: 12),
              _buildBreakdownRow(
                context,
                'Age Loading Percentage'.tr(),
                '${ageLoadingPerTotal.toStringAsFixed(2)}%',
              ),
              const SizedBox(height: 12),
              _buildBreakdownRow(
                context,
                'Age Loading Amount'.tr(),
                ageLoadingAmountTotal.toStringAsFixed(2),
              ),
              const SizedBox(height: 12),
              _buildBreakdownRow(
                context,
                'Total Amount'.tr(),
                totalAmountTotal.toStringAsFixed(2),
                isTotal: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
  Widget _buildBreakdownRow(
    BuildContext context,
    String label,
    String value, {
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isTotal ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    double amount, {
    bool isDiscount = false,
    bool isTotal = false,
    double? percentage,
  }) {
    String labelText = label;
    if (percentage != null && !isTotal) {
      labelText = '$label (${percentage.toStringAsFixed(0)}%)';
    }
    Widget amountWidget;
    if (isTotal) {
      amountWidget = CurrencyFormatter.formatCurrencyWithImage(
        amount.abs(),
        imageSize: 18.0,
        textStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
        spacing: 4.0,
        context: context,
      );
    } else {
      final sign = isDiscount ? '-' : '';
      final amountText = '$sign${amount.abs().toStringAsFixed(2)}';
      amountWidget = Text(
        amountText,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: isDiscount ? AppColors.success : AppColors.textPrimary,
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            labelText,
            style: TextStyle(
              fontSize: isTotal ? 18 : 16,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: isTotal ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
        amountWidget,
      ],
    );
  }
  Widget _buildPromoCodeSection(
    BuildContext context,
    LanguageProvider languageProvider,
    TravelProvider travelProvider,
  ) {
    final isArabic = languageProvider.language == 'ar';
    final isLoading =
        _isApplyingPromo ||
        _isCancellingPromo ||
        travelProvider.isLoadingPremium;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border, width: 1),
      ),
      color: AppColors.surfaceVariant,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Promo Code'.tr(),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            if (_isPromoApplied &&
                travelProvider.promoCode != null &&
                travelProvider.promoCode!.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.success.withOpacity(0.3),
                    width: 1,
                  ),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Promo code applied'.tr(),
                            style: TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            travelProvider.promoCode!,
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (isLoading)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      TextButton(
                        onPressed: _cancelPromoCode,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.error,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Cancel'.tr(),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                  ],
                ),
              )
            else
              Column(
                children: [
                  TextField(
                    controller: _promoCodeController,
                    decoration: InputDecoration(
                      hintText: 'Enter promo code'.tr(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _applyPromoCode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child:
                          _isApplyingPromo
                              ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                              : Text('Apply'.tr()),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}