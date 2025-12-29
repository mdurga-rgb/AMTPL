import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/medmal_provider.dart';
import '../config/theme.dart';
import '../core/utils/navigation_helper.dart';
import '../widgets/language_toggle_button.dart';
import '../models/medmal_premium_response.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
class MedmalCoverInfoScreen extends StatefulWidget {
  const MedmalCoverInfoScreen({super.key});
  @override
  State<MedmalCoverInfoScreen> createState() => _MedmalCoverInfoScreenState();
}
class _MedmalCoverInfoScreenState extends State<MedmalCoverInfoScreen> {
  final _promoCodeController = TextEditingController();
  bool _promoApplied = false;
  bool _isApplyingPromo = false;
  bool _isRemovingPromo = false;
  MedmalPremiumData? _cachedPremiumData;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final medmalProvider = Provider.of<MedmalProvider>(
          context,
          listen: false,
        );
        _cachedPremiumData = medmalProvider.premiumData;
        AppLogger.d(
          '💾 [COVER_INFO] Cached premium data on mount: ${_cachedPremiumData != null}',
        );
        _initializePromoCodeState(medmalProvider);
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
    _syncPromoCodeFromProvider();
    if (mounted) {
      final medmalProvider = Provider.of<MedmalProvider>(
        context,
        listen: false,
      );
      if (medmalProvider.premiumData != null) {
        _cachedPremiumData = medmalProvider.premiumData;
        AppLogger.d('💾 [COVER_INFO] Updated cached premium data from provider');
        _syncPromoCodeFromProvider();
      }
    }
  }
  void _initializePromoCodeState(MedmalProvider medmalProvider) {
    if (!mounted) return;
    final providerPromoCode = medmalProvider.promoCode ?? '';
    final premiumData = medmalProvider.premiumData ?? _cachedPremiumData;
    if (_promoCodeController.text != providerPromoCode) {
      _promoCodeController.text = providerPromoCode;
    }
    final isPromoApplied =
        providerPromoCode.isNotEmpty &&
        premiumData != null &&
        premiumData.promoDiscountAmount != null &&
        premiumData.promoDiscountAmount! > 0;
    if (_promoApplied != isPromoApplied) {
      setState(() {
        _promoApplied = isPromoApplied;
      });
      AppLogger.d(
        '🔄 [COVER_INFO] Promo code state initialized: applied=$isPromoApplied, code=$providerPromoCode, discount=${premiumData?.promoDiscountAmount}',
      );
    }
  }
  void _syncPromoCodeFromProvider() {
    if (!mounted) return;
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    final providerPromoCode = medmalProvider.promoCode ?? '';
    final premiumData = medmalProvider.premiumData ?? _cachedPremiumData;
    if (_promoCodeController.text != providerPromoCode) {
      _promoCodeController.text = providerPromoCode;
    }
    final isPromoApplied =
        providerPromoCode.isNotEmpty &&
        premiumData != null &&
        premiumData.promoDiscountAmount != null &&
        premiumData.promoDiscountAmount! > 0;
    if (_promoApplied != isPromoApplied) {
      setState(() {
        _promoApplied = isPromoApplied;
      });
      AppLogger.d(
        '🔄 [COVER_INFO] Promo code state synced: applied=$isPromoApplied, code=$providerPromoCode, discount=${premiumData?.promoDiscountAmount}',
      );
    }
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
        _promoApplied = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Promo code applied successfully'.tr()),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      setState(() {
        _promoApplied = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            medmalProvider.errorMessage ?? 'Failed to apply promo code'.tr(),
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
      _promoApplied = false;
      _promoCodeController.clear();
    });
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Promo code removed successfully'.tr()),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            medmalProvider.errorMessage ?? 'Failed to remove promo code'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
  double _getResponsivePadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) return 12.0;
    if (width < 600) return 16.0;
    if (width < 1024) return 20.0;
    return 24.0;
  }
  double _getResponsiveFontSize(
    BuildContext context, {
    required double mobile,
    required double tablet,
    required double desktop,
  }) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) return mobile;
    if (width < 1024) return tablet;
    return desktop;
  }
  bool _isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }
  Widget _buildBreakdownRow(
    BuildContext context,
    String label,
    double amount, {
    bool isBold = false,
    bool isTotal = false,
  }) {
    final isMobile = _isMobile(context);
    final fontSize = _getResponsiveFontSize(
      context,
      mobile: 14.0,
      tablet: 15.0,
      desktop: 16.0,
    );
    return Padding(
      padding: EdgeInsets.symmetric(vertical: isMobile ? 8.0 : 10.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
                color: isTotal ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              'SAR ${amount.toStringAsFixed(2)}',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
                color: isTotal ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, AuthProvider, ThemeProvider>(
      builder: (context, languageProvider, authProvider, themeProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              title: Text('Cover & Premium Information'.tr()),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed:
                    () => NavigationHelper.safePop(
                      context,
                      fallbackRoute: '/medmal',
                    ),
              ),
              actions: [LanguageToggleButton()],
            ),
            body: SafeArea(
              bottom: true,
              child: Consumer<MedmalProvider>(
                builder: (context, medmalProvider, child) {
                  final premiumData =
                      medmalProvider.premiumData ?? _cachedPremiumData;
                  if (medmalProvider.premiumData != null &&
                      medmalProvider.premiumData != _cachedPremiumData) {
                    _cachedPremiumData = medmalProvider.premiumData;
                  }
                  final padding = _getResponsivePadding(context);
                  final spacing =
                      MediaQuery.of(context).size.width < 600 ? 16.0 : 24.0;
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(padding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCoverInfoSection(context, medmalProvider),
                        SizedBox(height: spacing),
                        _buildPremiumInfoSection(context, premiumData),
                        SizedBox(height: spacing),
                        _buildAddAdditionalCoversButton(
                          context,
                          medmalProvider,
                        ),
                        SizedBox(height: spacing),
                        _buildPromoCodeSection(context),
                        SizedBox(height: spacing * 1.5),
                        _buildNavigationButtons(context),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildCoverInfoSection(
    BuildContext context,
    MedmalProvider medmalProvider,
  ) {
    final premiumData = medmalProvider.premiumData;
    final isMobile = _isMobile(context);
    final padding = _getResponsivePadding(context);
    final titleFontSize = _getResponsiveFontSize(
      context,
      mobile: 18.0,
      tablet: 20.0,
      desktop: 22.0,
    );
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(isMobile ? 12.0 : 16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cover Information',
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: isMobile ? 12.0 : 16.0),
          if (premiumData?.mandatoryCovers != null &&
              premiumData!.mandatoryCovers!.isNotEmpty) ...[
            ...premiumData.mandatoryCovers!.asMap().entries.map((entry) {
              final index = entry.key;
              final cover = entry.value;
              final serialNum = index + 1;
              final description =
                  cover['CoverDescriptionEn'.tr()]?.toString() ??
                  cover['CoverDescriptionAr'.tr()]?.toString() ??
                  cover['CoverDescription'.tr()]?.toString() ??
                  '';
              final premium =
                  cover['TotalPrice'.tr()]?.toDouble() ??
                  cover['Price']?.toDouble() ??
                  0.0;
              final sumInsured = cover['SumInsured'.tr()]?.toDouble();
              return Padding(
                padding: EdgeInsets.only(
                  bottom:
                      index < premiumData.mandatoryCovers!.length - 1
                          ? 12.0
                          : 0,
                ),
                child: _buildCoverCard(
                  context,
                  serialNum: serialNum,
                  description: description,
                  premium: premium,
                  sumInsured: sumInsured,
                ),
              );
            }),
          ] else ...[
            Center(
              child: Padding(
                padding: EdgeInsets.all(padding),
                child: Text(
                  'No cover information available'.tr(),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: _getResponsiveFontSize(
                      context,
                      mobile: 14.0,
                      tablet: 15.0,
                      desktop: 16.0,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
  Widget _buildCoverCard(
    BuildContext context, {
    required int serialNum,
    required String description,
    required double premium,
    double? sumInsured,
  }) {
    final isMobile = _isMobile(context);
    final cardPadding = isMobile ? 12.0 : 16.0;
    final fontSize = _getResponsiveFontSize(
      context,
      mobile: 14.0,
      tablet: 15.0,
      desktop: 16.0,
    );
    return Container(
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border.withOpacity(0.5), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: isMobile ? 28.0 : 32.0,
                height: isMobile ? 28.0 : 32.0,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Center(
                  child: Text(
                    serialNum.toString(),
                    style: TextStyle(
                      fontSize: isMobile ? 12.0 : 14.0,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
              SizedBox(width: isMobile ? 10.0 : 12.0),
              Expanded(
                child: Text(
                  description,
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 10.0 : 12.0),
          if (isMobile) ...[
            _buildInfoRow(
              context,
              'Premium'.tr(),
              'SAR ${premium.toStringAsFixed(2)}',
              isMobile: true,
            ),
            if (sumInsured != null) ...[
              SizedBox(height: 6),
              _buildInfoRow(
                context,
                'Sum Insured'.tr(),
                'SAR ${sumInsured.toStringAsFixed(2)}',
                isMobile: true,
              ),
            ],
          ] else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoRow(
                  context,
                  'Premium'.tr(),
                  'SAR ${premium.toStringAsFixed(2)}',
                  isMobile: false,
                ),
                if (sumInsured != null)
                  _buildInfoRow(
                    context,
                    'Sum Insured'.tr(),
                    'SAR ${sumInsured.toStringAsFixed(2)}',
                    isMobile: false,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value, {
    required bool isMobile,
  }) {
    final fontSize = _getResponsiveFontSize(
      context,
      mobile: 13.0,
      tablet: 14.0,
      desktop: 15.0,
    );
    if (isMobile) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      );
    } else {
      return Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: fontSize - 1,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );
    }
  }
  Widget _buildPremiumInfoSection(
    BuildContext context,
    MedmalPremiumData? premiumData,
  ) {
    final isMobile = _isMobile(context);
    final padding = _getResponsivePadding(context);
    final titleFontSize = _getResponsiveFontSize(
      context,
      mobile: 18.0,
      tablet: 20.0,
      desktop: 22.0,
    );
    if (premiumData == null) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(isMobile ? 12.0 : 16.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(padding * 2),
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(isMobile ? 12.0 : 16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Premium Information in SAR',
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: isMobile ? 16.0 : 20.0),
          _buildPremiumRow(
            context,
            label: 'Total Premium (Excluding VAT)'.tr(),
            amount: premiumData.totalExcludingVat ?? 0.0,
            isHighlighted: false,
          ),
          SizedBox(height: isMobile ? 10.0 : 12.0),
          _buildPremiumRow(
            context,
            label: 'Value Added Tax'.tr(),
            amount: premiumData.vatAmount ?? 0.0,
            subtitle: '${(premiumData.vatPercentage ?? 15.0).toInt()}%',
            isHighlighted: false,
          ),
          SizedBox(height: isMobile ? 10.0 : 12.0),
          _buildPremiumRow(
            context,
            label: 'Total Premium Including VAT'.tr(),
            amount: premiumData.totalIncludingVat ?? 0.0,
            isHighlighted: true,
          ),
          SizedBox(height: isMobile ? 16.0 : 20.0),
          Container(
            decoration: BoxDecoration(
              color: AppColors.background.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Theme(
              data: Theme.of(context).copyWith(
                dividerColor: Colors.transparent,
                expansionTileTheme: ExpansionTileThemeData(
                  iconColor: AppColors.primary,
                  collapsedIconColor: AppColors.primary,
                ),
              ),
              child: ExpansionTile(
                initiallyExpanded: false,
                tilePadding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 12.0 : 16.0,
                  vertical: isMobile ? 8.0 : 10.0,
                ),
                childrenPadding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 12.0 : 16.0,
                  vertical: isMobile ? 8.0 : 12.0,
                ),
                title: Text(
                  'Premium Breakdown',
                  style: TextStyle(
                    fontSize: _getResponsiveFontSize(
                      context,
                      mobile: 15.0,
                      tablet: 16.0,
                      desktop: 17.0,
                    ),
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                children: [
                  Builder(
                    builder: (context) {
                      double promoDiscountAmount = 0.0;
                      double? promoDiscountPercentage;
                      final mandatoryCovers = premiumData.mandatoryCovers ?? [];
                      final additionalCovers =
                          premiumData.additionalCovers ?? [];
                      final allCovers = [
                        ...mandatoryCovers,
                        ...additionalCovers,
                      ];
                      for (final cover in allCovers) {
                        final promoDiscAmount =
                            (cover['PromoDiscountAmount'] as num?)
                                ?.toDouble() ??
                            0.0;
                        promoDiscountAmount += promoDiscAmount;
                        if (promoDiscountPercentage == null &&
                            promoDiscAmount > 0) {
                          promoDiscountPercentage =
                              (cover['PromoDiscountPer'] as num?)?.toDouble();
                        }
                      }
                      final calculatedTotalExcludingVat =
                          (premiumData.grossPremium ?? 0.0) -
                          (premiumData.ncdAmount ?? 0.0) -
                          promoDiscountAmount;
                      return Column(
                        children: [
                          _buildBreakdownRow(
                            context,
                            'Gross Premium',
                            premiumData.grossPremium ?? 0.0,
                          ),
                          if ((premiumData.ncdAmount ?? 0.0) > 0) ...[
                            SizedBox(height: isMobile ? 8.0 : 10.0),
                            _buildBreakdownRow(
                              context,
                              'NCD Amount (${(premiumData.ncdPercentage ?? 0.0).toInt()}%)',
                              -(premiumData.ncdAmount ?? 0.0),
                            ),
                          ],
                          if (promoDiscountAmount > 0) ...[
                            SizedBox(height: isMobile ? 8.0 : 10.0),
                            _buildBreakdownRow(
                              context,
                              promoDiscountPercentage != null
                                  ? 'Promo Code Discount (${promoDiscountPercentage.toStringAsFixed(0)}%)'
                                  : 'Promo Code Discount',
                              -promoDiscountAmount,
                            ),
                          ],
                          SizedBox(height: isMobile ? 8.0 : 10.0),
                          _buildBreakdownRow(
                            context,
                            'Total Premium (Excluding VAT)',
                            calculatedTotalExcludingVat,
                            isBold: true,
                          ),
                          SizedBox(height: isMobile ? 8.0 : 10.0),
                          _buildBreakdownRow(
                            context,
                            'Value Added Tax (${(premiumData.vatPercentage ?? 15.0).toInt()}%)',
                            premiumData.vatAmount ?? 0.0,
                          ),
                          SizedBox(height: isMobile ? 8.0 : 10.0),
                          _buildBreakdownRow(
                            context,
                            'Total Premium (Including VAT)',
                            premiumData.totalIncludingVat ?? 0.0,
                            isBold: true,
                            isTotal: true,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildPremiumRow(
    BuildContext context, {
    required String label,
    required double amount,
    String? subtitle,
    required bool isHighlighted,
  }) {
    final isMobile = _isMobile(context);
    final fontSize = _getResponsiveFontSize(
      context,
      mobile: 14.0,
      tablet: 15.0,
      desktop: 16.0,
    );
    final amountFontSize = _getResponsiveFontSize(
      context,
      mobile: isHighlighted ? 16.0 : 14.0,
      tablet: isHighlighted ? 18.0 : 15.0,
      desktop: isHighlighted ? 20.0 : 16.0,
    );
    return Container(
      padding: EdgeInsets.all(isMobile ? 12.0 : 14.0),
      decoration: BoxDecoration(
        color:
            isHighlighted
                ? AppColors.primary.withOpacity(0.1)
                : AppColors.background.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
        border:
            isHighlighted
                ? Border.all(
                  color: AppColors.primary.withOpacity(0.3),
                  width: 1.5,
                )
                : null,
      ),
      child:
          isMobile
              ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight:
                          isHighlighted ? FontWeight.w600 : FontWeight.w400,
                      color:
                          isHighlighted
                              ? AppColors.primary
                              : AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: fontSize - 2,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  SizedBox(height: 6),
                  Text(
                    'SAR ${amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: amountFontSize,
                      fontWeight: FontWeight.w700,
                      color:
                          isHighlighted
                              ? AppColors.primary
                              : AppColors.textPrimary,
                    ),
                  ),
                ],
              )
              : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: fontSize,
                            fontWeight:
                                isHighlighted
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                            color:
                                isHighlighted
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                          ),
                        ),
                        if (subtitle != null) ...[
                          SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: fontSize - 2,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Text(
                    'SAR ${amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: amountFontSize,
                      fontWeight: FontWeight.w700,
                      color:
                          isHighlighted
                              ? AppColors.primary
                              : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
    );
  }
  Widget _buildPromoCodeSection(BuildContext context) {
    final isMobile = _isMobile(context);
    final padding = _getResponsivePadding(context);
    final titleFontSize = _getResponsiveFontSize(
      context,
      mobile: 16.0,
      tablet: 17.0,
      desktop: 18.0,
    );
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Promo Code',
            style: TextStyle(
              fontSize: titleFontSize,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: isMobile ? 12.0 : 16.0),
          isMobile
              ? Column(
                children: [
                  TextFormField(
                    controller: _promoCodeController,
                    decoration: InputDecoration(
                      hintText: 'Enter promo code'.tr(),
                      prefixIcon: const Icon(
                        Icons.local_offer,
                        color: AppColors.textSecondary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: isMobile ? 14 : 16,
                      ),
                    ),
                  ),
                  SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isApplyingPromo ? null : _applyPromoCode,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.background,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.symmetric(
                          vertical: isMobile ? 14 : 16,
                        ),
                        minimumSize: Size(0, 48),
                      ),
                      child:
                          _isApplyingPromo
                              ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.background,
                                  ),
                                ),
                              )
                              : Text('Apply'.tr()),
                    ),
                  ),
                ],
              )
              : Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _promoCodeController,
                      decoration: InputDecoration(
                        hintText: 'Enter promo code'.tr(),
                        prefixIcon: const Icon(
                          Icons.local_offer,
                          color: AppColors.textSecondary,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isApplyingPromo ? null : _applyPromoCode,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      minimumSize: Size(0, 48),
                    ),
                    child:
                        _isApplyingPromo
                            ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.background,
                                ),
                              ),
                            )
                            : Text('Apply'.tr()),
                  ),
                ],
              ),
          if (_promoApplied) ...[
            SizedBox(height: isMobile ? 10.0 : 12.0),
            Container(
              padding: EdgeInsets.all(isMobile ? 10.0 : 12.0),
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
                    size: isMobile ? 18.0 : 20.0,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Promo code applied successfully!',
                      style: TextStyle(
                        fontSize: _getResponsiveFontSize(
                          context,
                          mobile: 13.0,
                          tablet: 14.0,
                          desktop: 15.0,
                        ),
                        color: AppColors.success,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  TextButton(
                    onPressed: _isRemovingPromo ? null : _removePromoCode,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: Size(0, 36),
                    ),
                    child:
                        _isRemovingPromo
                            ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primary,
                                ),
                              ),
                            )
                            : Text(
                              'Remove'.tr(),
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: _getResponsiveFontSize(
                                  context,
                                  mobile: 13.0,
                                  tablet: 14.0,
                                  desktop: 15.0,
                                ),
                              ),
                            ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
  Widget _buildAddAdditionalCoversButton(
    BuildContext context,
    MedmalProvider medmalProvider,
  ) {
    final premiumData = medmalProvider.premiumData;
    final hasAdditionalCovers =
        premiumData?.additionalCovers != null &&
        premiumData!.additionalCovers!.isNotEmpty;
    final selectedCount = medmalProvider.selectedAdditionalCovers.length;
    if (!hasAdditionalCovers) {
      return const SizedBox.shrink();
    }
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _showAdditionalCoversSheet(context, medmalProvider),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_circle_outline, size: 20),
            const SizedBox(width: 8),
            Text(
              selectedCount > 0
                  ? 'Add Additional Covers ($selectedCount selected)'
                  : 'Add Additional Covers',
            ),
          ],
        ),
      ),
    );
  }
  void _showAdditionalCoversSheet(
    BuildContext context,
    MedmalProvider medmalProvider,
  ) {
    final premiumData = medmalProvider.premiumData;
    final additionalCovers = premiumData?.additionalCovers ?? [];
    if (additionalCovers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No additional covers available'.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.language == 'ar';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => SafeArea(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewPadding.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 12),
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Additional Covers',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (medmalProvider.selectedAdditionalCovers.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              medmalProvider.setSelectedAdditionalCovers([]);
                            },
                            child: Text('Clear All'.tr()),
                          ),
                      ],
                    ),
                  ),
                  Divider(height: 1),
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.all(20),
                      itemCount: additionalCovers.length,
                      itemBuilder: (context, index) {
                        final cover = additionalCovers[index];
                        final isSelected = medmalProvider
                            .isAdditionalCoverSelected(cover);
                        final description =
                            isArabic
                                ? (cover['CoverDescriptionAr'.tr()]
                                        ?.toString() ??
                                    cover['CoverDescription_Ar']?.toString() ??
                                    cover['CoverDescription'.tr()]
                                        ?.toString() ??
                                    '')
                                : (cover['CoverDescriptionEn'.tr()]
                                        ?.toString() ??
                                    cover['CoverDescription'.tr()]
                                        ?.toString() ??
                                    '');
                        final price =
                            cover['TotalPrice'.tr()]?.toDouble() ??
                            cover['Price']?.toDouble() ??
                            0.0;
                        final vatAmount =
                            cover['VatAmount'.tr()]?.toDouble() ??
                            cover['Vat_Amount']?.toDouble() ??
                            0.0;
                        final sumInsured = cover['SumInsured'.tr()]?.toDouble();
                        return Card(
                          margin: EdgeInsets.only(bottom: 12),
                          child: CheckboxListTile(
                            title: Text(
                              description,
                              style: TextStyle(
                                fontWeight:
                                    isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (sumInsured != null) ...[
                                  SizedBox(height: 4),
                                  Text(
                                    'Sum Insured: SAR ${sumInsured.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                                SizedBox(height: 4),
                                Text(
                                  'Price: SAR ${price.toStringAsFixed(2)}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                if (vatAmount > 0) ...[
                                  SizedBox(height: 2),
                                  Text(
                                    'VAT: SAR ${vatAmount.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            value: isSelected,
                            onChanged: (bool? value) {
                              medmalProvider.toggleAdditionalCover(cover);
                            },
                            activeColor: AppColors.primary,
                          ),
                        );
                      },
                    ),
                  ),
                  if (medmalProvider.selectedAdditionalCovers.isNotEmpty) ...[
                    Divider(height: 1),
                    Padding(
                      padding: EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Selected Covers Total',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                'SAR ${_calculateSelectedCoversTotal(medmalProvider.selectedAdditionalCovers).toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.background,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: Text('Done'.tr()),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else
                    Padding(
                      padding: EdgeInsets.all(20),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.background,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text('Close'.tr()),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
    );
  }
  double _calculateSelectedCoversTotal(
    List<Map<String, dynamic>> selectedCovers,
  ) {
    double total = 0.0;
    for (var cover in selectedCovers) {
      final price =
          cover['TotalPrice'.tr()]?.toDouble() ??
          cover['Price']?.toDouble() ??
          0.0;
      final vatAmount =
          cover['VatAmount'.tr()]?.toDouble() ??
          cover['Vat_Amount']?.toDouble() ??
          0.0;
      total += price + vatAmount;
    }
    return total;
  }
  Widget _buildNavigationButtons(BuildContext context) {
    final isMobile = _isMobile(context);
    final padding = _getResponsivePadding(context);
    final buttonPadding = isMobile ? 14.0 : 16.0;
    return Container(
      padding: EdgeInsets.only(
        left: padding,
        right: padding,
        top: padding,
        bottom: padding + MediaQuery.of(context).viewPadding.bottom,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed:
                  () => NavigationHelper.safePop(
                    context,
                    fallbackRoute: '/medmal',
                  ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(vertical: buttonPadding),
                minimumSize: Size(0, 48),
              ),
              child: Text(
                'Previous',
                style: TextStyle(
                  fontSize: _getResponsiveFontSize(
                    context,
                    mobile: 15.0,
                    tablet: 16.0,
                    desktop: 16.0,
                  ),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          SizedBox(width: isMobile ? 12.0 : 16.0),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                context.go('/medmal-insured-info');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(vertical: buttonPadding),
                minimumSize: Size(0, 48),
                elevation: 2,
              ),
              child: Text(
                'Next'.tr(),
                style: TextStyle(
                  fontSize: _getResponsiveFontSize(
                    context,
                    mobile: 15.0,
                    tablet: 16.0,
                    desktop: 16.0,
                  ),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}