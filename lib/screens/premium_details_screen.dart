import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/motor_insurance_provider.dart';
import '../core/providers/motor_details_provider.dart';
import '../core/providers/language_provider.dart';
import '../config/theme.dart';
import '../models/motor_premium_response.dart';
import '../widgets/language_toggle_button.dart';
import 'widgets/back_confirmation_dialog.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/utils/app_logger.dart';
class PremiumDetailsScreen extends StatefulWidget {
  const PremiumDetailsScreen({super.key});
  @override
  State<PremiumDetailsScreen> createState() => _PremiumDetailsScreenState();
}
class _PremiumDetailsScreenState extends State<PremiumDetailsScreen> {
  bool _isDialogShown = false;
  bool _isInPurchaseFlow = false;
  void _showLoadingDialog(BuildContext context) {
    if (!_isDialogShown && mounted) {
      _isDialogShown = true;
      showGeneralDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withOpacity(0.5),
        routeSettings: const RouteSettings(name: 'loading_overlay'),
        pageBuilder:
            (context, animation, secondaryAnimation) =>
                _buildLoadingOverlay(context),
      );
    }
  }
  void _dismissLoadingDialog(BuildContext context) {
    if (_isDialogShown && mounted) {
      _isDialogShown = false;
      try {
        final navigator = Navigator.of(context, rootNavigator: true);
        if (navigator.canPop()) {
          navigator.pop();
        }
      } catch (e) {
        AppLogger.d('Error dismissing loading dialog: $e');
        _isDialogShown = false;
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<MotorInsuranceProvider>(
      builder: (context, motorProvider, _) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (motorProvider.isLoadingPremium &&
              !_isDialogShown &&
              !_isInPurchaseFlow) {
            _showLoadingDialog(context);
          } else if (!motorProvider.isLoadingPremium && _isDialogShown) {
            _dismissLoadingDialog(context);
          }
        });
        final premiumData = motorProvider.premiumData;
        AppLogger.d(
          '🔄 [PREMIUM_DETAILS] Building with MotorInsuranceProvider data',
        );
        AppLogger.d('   - Has Premium Data: ${premiumData != null}');
        if (premiumData != null) {
          AppLogger.d(
            '   - Total Including VAT: ${premiumData.totalIncludingVat}',
          );
          AppLogger.d('   - Surplus Amount: ${premiumData.surplusAmount}');
          AppLogger.d('   - Is Surplus Used: ${motorProvider.isSurplusUsed}');
          AppLogger.d(
            '   - Selected Covers: ${motorProvider.selectedAdditionalCovers.length}',
          );
        }
        if (premiumData == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Text('Premium Information'.tr()),
              elevation: 0,
              backgroundColor: AppColors.background,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/dashboard'),
              ),
              actions: [LanguageToggleButton()],
            ),
            body: SafeArea(
              bottom: true,
              child: Center(child: Text('No premium data available'.tr())),
            ),
          );
        }
        final selectedCovers = motorProvider.selectedAdditionalCovers;
        final surplusAmount = motorProvider.surplusAmount ?? 0.0;
        final isSurplusUsed = motorProvider.isSurplusUsed ? 1 : 0;
        final surplusInquiryId = motorProvider.surplusInquiryId ?? '';
        final tplTotal = premiumData.tplPremiumDetails?.totalAmount ?? 0.0;
        final compTotal = premiumData.compPremiumDetails?.totalAmount ?? 0.0;
        final selectedCoversHash =
            selectedCovers.isEmpty ? '0' : selectedCovers.join(',');
        final premiumDataKey =
            'tpl_${tplTotal}_comp_${compTotal}_surplus_${surplusAmount}_used_${isSurplusUsed}_inquiry_${surplusInquiryId}_covers_${selectedCoversHash.hashCode}';
        final tplData = _extractPremiumData(
          premiumData,
          '5515',
          selectedCovers,
        );
        final compData = _extractPremiumData(
          premiumData,
          '5520',
          selectedCovers,
        );
        AppLogger.d('🔄 [PREMIUM_DETAILS] Rebuilding UI with premium data:');
        AppLogger.d('   - Premium Data Key: $premiumDataKey');
        AppLogger.d('   - Selected Covers: ${selectedCovers.length}');
        AppLogger.d('   - TPL Total: $tplTotal');
        AppLogger.d('   - COMP Total: $compTotal');
        AppLogger.d('   - Surplus: $surplusAmount (used: $isSurplusUsed)');
        return Scaffold(
          key: ValueKey('premium_screen_$premiumDataKey'),
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text('Premium Information'.tr()),
            elevation: 0,
            backgroundColor: AppColors.background,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed:
                  motorProvider.isLoadingPremium
                      ? null
                      : () async {
                        final shouldExit = await BackConfirmationDialog.show(
                          context,
                        );
                        if (!shouldExit) {
                          return;
                        }
                        context.go('/dashboard');
                      },
            ),
            actions: const [LanguageToggleButton()],
          ),
          body: SafeArea(
            bottom: true,
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final padding =
                          constraints.maxWidth < 600
                              ? 16.0
                              : constraints.maxWidth < 960
                              ? 24.0
                              : 32.0;
                      return SingleChildScrollView(
                        padding: EdgeInsets.all(padding),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildPremiumCardsSection(
                              context,
                              tplData,
                              compData,
                              premiumData,
                              tplTotal,
                              compTotal,
                              surplusAmount,
                              isSurplusUsed,
                              selectedCoversHash,
                              selectedCovers,
                            ),
                            SizedBox(
                              height: constraints.maxWidth < 600 ? 16.0 : 20.0,
                            ),
                            _buildPromoCodeSection(context),
                            SizedBox(height: 12),
                            _buildApplyButton(context),
                            SizedBox(height: 80),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                _buildStickyFooter(context),
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _buildPremiumCardsSection(
    BuildContext context,
    PremiumCardData? tplData,
    PremiumCardData? compData,
    MotorPremiumData? premiumData,
    double tplTotal,
    double compTotal,
    double surplusAmount,
    int isSurplusUsed,
    String selectedCoversHash,
    Set<String> selectedCovers,
  ) {
    return Consumer<MotorInsuranceProvider>(
      builder: (context, motorProvider, _) {
        final selectedInsuranceType = motorProvider.selectedInsuranceType;
        final isTplSelected = selectedInsuranceType == 'TPL'.tr();
        final isCompSelected = selectedInsuranceType == 'Comprehensive'.tr();
        final selectedCovers = motorProvider.selectedAdditionalCovers;
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isMobile = width < 600;
            final isDesktop = width >= 960;
            final cardSpacing = isMobile ? 8.0 : 16.0;
            final headerSpacing = isMobile ? 8.0 : 20.0;
            if (isMobile) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (premiumData != null &&
                      (tplData != null ||
                          premiumData.mandatoryCovers?.any(
                                (c) => c.productCode == '5515',
                              ) ==
                              true))
                    InkWell(
                      onTap: () async {
                        motorProvider.setSelectedInsuranceType('TPL'.tr());
                        final success = await motorProvider.refreshPremium();
                        if (context.mounted && success) {
                          AppLogger.d(
                            '✅ [PREMIUM_DETAILS] Premium updated after TPL selection - Total: ${motorProvider.premiumData?.totalIncludingVat}',
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: _PremiumCard(
                        key: ValueKey(
                          'tpl_card_${tplTotal}_surplus_${surplusAmount}_used_${isSurplusUsed}_covers_${selectedCoversHash.hashCode}',
                        ),
                        data:
                            tplData ??
                            _extractPremiumData(
                              premiumData,
                              '5515',
                              selectedCovers,
                            ) ??
                            PremiumCardData(
                              grossPremium: 0,
                              ncdAmount: 0,
                              totalExcludingVat: 0,
                              vatAmount: 0,
                              totalIncludingVat: 0,
                            ),
                        badgeLabel: 'TPL'.tr(),
                        badgeColor: const Color(0xFF81C784),
                        productCode: '5515',
                        premiumData: premiumData,
                        onViewMore: () {
                          final cardData =
                              tplData ??
                              _extractPremiumData(
                                premiumData,
                                '5515',
                                selectedCovers,
                              ) ??
                              PremiumCardData(
                                grossPremium: 0,
                                ncdAmount: 0,
                                totalExcludingVat: 0,
                                vatAmount: 0,
                                totalIncludingVat: 0,
                              );
                          _showPremiumDetailsSheet(
                            context,
                            cardData,
                            '5515',
                            'TPL'.tr(),
                            premiumData,
                          );
                        },
                        isSelected: isTplSelected,
                        formatAmount: _formatAmount,
                        getKeyBenefits:
                            (code) => _getKeyBenefits(premiumData, code),
                      ),
                    ),
                  if (premiumData != null &&
                      (tplData != null ||
                          premiumData.mandatoryCovers?.any(
                                (c) => c.productCode == '5515',
                              ) ==
                              true) &&
                      (compData != null ||
                          premiumData.mandatoryCovers?.any(
                                (c) => c.productCode == '5520',
                              ) ==
                              true))
                    SizedBox(height: cardSpacing),
                  if (premiumData != null &&
                      (compData != null ||
                          premiumData.mandatoryCovers?.any(
                                (c) => c.productCode == '5520',
                              ) ==
                              true))
                    InkWell(
                      onTap: () async {
                        motorProvider.setSelectedInsuranceType(
                          'Comprehensive'.tr(),
                        );
                        final success = await motorProvider.refreshPremium();
                        if (context.mounted && success) {
                          AppLogger.d(
                            '✅ [PREMIUM_DETAILS] Premium updated after Comprehensive selection - Total: ${motorProvider.premiumData?.totalIncludingVat}',
                          );
                        }
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: _PremiumCard(
                        key: ValueKey(
                          'comp_card_${compTotal}_surplus_${surplusAmount}_used_${isSurplusUsed}_covers_${selectedCoversHash.hashCode}',
                        ),
                        data:
                            compData ??
                            _extractPremiumData(
                              premiumData,
                              '5520',
                              selectedCovers,
                            ) ??
                            PremiumCardData(
                              grossPremium: 0,
                              ncdAmount: 0,
                              totalExcludingVat: 0,
                              vatAmount: 0,
                              totalIncludingVat: 0,
                            ),
                        badgeLabel: 'Comprehensive'.tr(),
                        badgeColor: const Color(0xFF4DB6AC),
                        productCode: '5520',
                        premiumData: premiumData,
                        onViewMore: () {
                          final cardData =
                              compData ??
                              _extractPremiumData(
                                premiumData,
                                '5520',
                                selectedCovers,
                              ) ??
                              PremiumCardData(
                                grossPremium: 0,
                                ncdAmount: 0,
                                totalExcludingVat: 0,
                                vatAmount: 0,
                                totalIncludingVat: 0,
                              );
                          _showPremiumDetailsSheet(
                            context,
                            cardData,
                            '5520',
                            'Comprehensive'.tr(),
                            premiumData,
                          );
                        },
                        isSelected: isCompSelected,
                        formatAmount: _formatAmount,
                        getKeyBenefits:
                            (code) => _getKeyBenefits(premiumData, code),
                      ),
                    ),
                ],
              );
            } else {
              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 960.0 : double.infinity,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (premiumData != null &&
                          (tplData != null ||
                              premiumData.mandatoryCovers?.any(
                                    (c) => c.productCode == '5515',
                                  ) ==
                                  true))
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              motorProvider.setSelectedInsuranceType(
                                'TPL'.tr(),
                              );
                              final success =
                                  await motorProvider.refreshPremium();
                              if (context.mounted && success) {
                                AppLogger.d(
                                  '✅ [PREMIUM_DETAILS] Premium updated after TPL selection (desktop) - Total: ${motorProvider.premiumData?.totalIncludingVat}',
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: _PremiumCard(
                              key: ValueKey(
                                'tpl_card_desktop_${tplTotal}_surplus_${surplusAmount}_used_${isSurplusUsed}_covers_${selectedCoversHash.hashCode}',
                              ),
                              data:
                                  tplData ??
                                  _extractPremiumData(
                                    premiumData,
                                    '5515',
                                    selectedCovers,
                                  ) ??
                                  PremiumCardData(
                                    grossPremium: 0,
                                    ncdAmount: 0,
                                    totalExcludingVat: 0,
                                    vatAmount: 0,
                                    totalIncludingVat: 0,
                                  ),
                              badgeLabel: 'TPL'.tr(),
                              badgeColor: const Color(0xFF81C784),
                              productCode: '5515',
                              premiumData: premiumData,
                              onViewMore: () {
                                final cardData =
                                    tplData ??
                                    _extractPremiumData(
                                      premiumData,
                                      '5515',
                                      selectedCovers,
                                    ) ??
                                    PremiumCardData(
                                      grossPremium: 0,
                                      ncdAmount: 0,
                                      totalExcludingVat: 0,
                                      vatAmount: 0,
                                      totalIncludingVat: 0,
                                    );
                                _showPremiumDetailsSheet(
                                  context,
                                  cardData,
                                  '5515',
                                  'TPL'.tr(),
                                  premiumData,
                                );
                              },
                              isSelected: isTplSelected,
                              formatAmount: _formatAmount,
                              getKeyBenefits:
                                  (code) => _getKeyBenefits(premiumData, code),
                            ),
                          ),
                        ),
                      if (premiumData != null &&
                          (tplData != null ||
                              premiumData.mandatoryCovers?.any(
                                    (c) => c.productCode == '5515',
                                  ) ==
                                  true) &&
                          (compData != null ||
                              premiumData.mandatoryCovers?.any(
                                    (c) => c.productCode == '5520',
                                  ) ==
                                  true))
                        SizedBox(width: cardSpacing),
                      if (premiumData != null &&
                          (compData != null ||
                              premiumData.mandatoryCovers?.any(
                                    (c) => c.productCode == '5520',
                                  ) ==
                                  true))
                        Expanded(
                          child: InkWell(
                            onTap: () async {
                              motorProvider.setSelectedInsuranceType(
                                'Comprehensive'.tr(),
                              );
                              final success =
                                  await motorProvider.refreshPremium();
                              if (context.mounted && success) {
                                AppLogger.d(
                                  '✅ [PREMIUM_DETAILS] Premium updated after Comprehensive selection (desktop) - Total: ${motorProvider.premiumData?.totalIncludingVat}',
                                );
                              }
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: _PremiumCard(
                              key: ValueKey(
                                'comp_card_desktop_${compTotal}_surplus_${surplusAmount}_used_${isSurplusUsed}_covers_${selectedCoversHash.hashCode}',
                              ),
                              data:
                                  compData ??
                                  _extractPremiumData(
                                    premiumData,
                                    '5520',
                                    selectedCovers,
                                  ) ??
                                  PremiumCardData(
                                    grossPremium: 0,
                                    ncdAmount: 0,
                                    totalExcludingVat: 0,
                                    vatAmount: 0,
                                    totalIncludingVat: 0,
                                  ),
                              badgeLabel: 'Comprehensive'.tr(),
                              badgeColor: const Color(0xFF4DB6AC),
                              productCode: '5520',
                              premiumData: premiumData,
                              onViewMore: () {
                                final cardData =
                                    compData ??
                                    _extractPremiumData(
                                      premiumData,
                                      '5520',
                                      selectedCovers,
                                    ) ??
                                    PremiumCardData(
                                      grossPremium: 0,
                                      ncdAmount: 0,
                                      totalExcludingVat: 0,
                                      vatAmount: 0,
                                      totalIncludingVat: 0,
                                    );
                                _showPremiumDetailsSheet(
                                  context,
                                  cardData,
                                  '5520',
                                  'Comprehensive'.tr(),
                                  premiumData,
                                );
                              },
                              isSelected: isCompSelected,
                              formatAmount: _formatAmount,
                              getKeyBenefits:
                                  (code) => _getKeyBenefits(premiumData, code),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }
          },
        );
      },
    );
  }
  void _showPremiumDetailsSheet(
    BuildContext context,
    PremiumCardData cardData,
    String productCode,
    String insuranceType,
    MotorPremiumData? premiumData,
  ) {
    if (premiumData == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: true,
      enableDrag: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: _PremiumDetailsBottomSheet(
              cardData: cardData,
              productCode: productCode,
              insuranceType: insuranceType,
              premiumData: premiumData,
              onPurchase: () {
                Navigator.of(context).pop();
                _handlePurchase(context, insuranceType);
              },
              getAdditionalCoversForProduct:
                  (code) => _getAdditionalCoversForProduct(premiumData, code),
              formatAmount: _formatAmount,
              onPremiumUpdated: () {},
            ),
          ),
    );
  }
  Widget _buildPremiumDistributionSection(
    BuildContext context,
    MotorPremiumData? premiumData,
    PremiumCardData? tplData,
    PremiumCardData? compData,
  ) {
    if (premiumData == null) return const SizedBox.shrink();
    return Consumer<MotorInsuranceProvider>(
      builder: (context, motorProvider, _) {
        final selectedInsuranceType = motorProvider.selectedInsuranceType;
        final isTplSelected = selectedInsuranceType == 'TPL'.tr();
        final isCompSelected = selectedInsuranceType == 'Comprehensive'.tr();
        PremiumCardData? selectedData;
        String productCode;
        String productName;
        if (isTplSelected && tplData != null) {
          selectedData = tplData;
          productCode = '5515';
          productName = 'TPL';
        } else if (isCompSelected && compData != null) {
          selectedData = compData;
          productCode = '5520';
          productName = 'Comprehensive';
        } else if (tplData != null) {
          selectedData = tplData;
          productCode = '5515';
          productName = 'TPL';
        } else if (compData != null) {
          selectedData = compData;
          productCode = '5520';
          productName = 'Comprehensive';
        } else {
          return const SizedBox.shrink();
        }
        final mandatoryCovers = _getMandatoryCovers(premiumData);
        final coversForProduct =
            mandatoryCovers
                .where((cover) => cover.productCode == productCode)
                .toList();
        double sumInsured = 0.0;
        for (var cover in coversForProduct) {
          sumInsured += cover.price ?? 0.0;
        }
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
                Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '$productName Distribution'.tr(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (sumInsured > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Sum Insured',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          _formatAmount(sumInsured),
                          style: Theme.of(
                            context,
                          ).textTheme.bodyLarge?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.border.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      _buildDistributionRow(
                        context,
                        'NCD Amount',
                        _formatAmount(selectedData.ncdAmount),
                        isDiscount: true,
                      ),
                      const SizedBox(height: 8),
                      _buildDistributionRow(
                        context,
                        'Total (Excluding VAT)',
                        _formatAmount(selectedData.totalExcludingVat),
                      ),
                      const SizedBox(height: 8),
                      _buildDistributionRow(
                        context,
                        'VAT (${premiumData.vatPercentage?.toStringAsFixed(0) ?? '15'}%)',
                        _formatAmount(selectedData.vatAmount),
                      ),
                      const Divider(height: 24),
                      _buildDistributionRow(
                        context,
                        'Total (Including VAT)',
                        _formatAmount(selectedData.totalIncludingVat),
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _buildDistributionRow(
    BuildContext context,
    String label,
    String value, {
    bool isDiscount = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: isTotal ? AppColors.primary : AppColors.textSecondary,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color:
                isTotal
                    ? AppColors.primary
                    : isDiscount
                    ? AppColors.success
                    : AppColors.textPrimary,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
  Widget _buildSurplusPaymentSection(BuildContext context) {
    return Consumer<MotorInsuranceProvider>(
      builder: (context, motorProvider, _) {
        final surplusAmount = motorProvider.surplusAmount;
        if (surplusAmount == null) {
          return const SizedBox.shrink();
        }
        final selectedInsuranceType = motorProvider.selectedInsuranceType;
        String productCode;
        if (selectedInsuranceType == 'TPL'.tr()) {
          productCode = '5515';
        } else if (selectedInsuranceType == 'Comprehensive'.tr()) {
          productCode = '5520';
        } else {
          productCode = '5515';
        }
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
                Row(
                  children: [
                    Icon(
                      Icons.payment_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Surplus Payment',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Use surplus amount: ${_formatAmount(surplusAmount)}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  value: motorProvider.getSurplusUsed(productCode),
                  onChanged:
                      motorProvider.isLoadingPremium
                          ? null
                          : (value) async {
                            motorProvider.setSurplusUsed(
                              value ?? false,
                              productCode,
                            );
                            if (context.mounted) {
                              final success =
                                  await motorProvider.refreshPremium();
                              if (context.mounted) {
                                if (success) {
                                  AppLogger.d(
                                    '✅ [PREMIUM_DETAILS] Premium auto-updated after surplus toggle - Total: ${motorProvider.premiumData?.totalIncludingVat}',
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Premium updated successfully'.tr(),
                                      ),
                                      backgroundColor: AppColors.success,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        motorProvider.error ??
                                            'Failed to update premium'.tr(),
                                      ),
                                      backgroundColor: AppColors.error,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  );
                                  motorProvider.setSurplusUsed(
                                    !(value ?? false),
                                    productCode,
                                  );
                                }
                              }
                            }
                          },
                  activeColor: AppColors.primary,
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                if (motorProvider.isLoadingPremium)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Updating premium...',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _buildAdditionalCoversSummarySection(
    BuildContext context,
    MotorPremiumData? premiumData,
  ) {
    if (premiumData == null) return const SizedBox.shrink();
    return Consumer<MotorInsuranceProvider>(
      builder: (context, motorProvider, _) {
        final selectedInsuranceType = motorProvider.selectedInsuranceType;
        String productCode;
        if (selectedInsuranceType == 'TPL'.tr()) {
          productCode = '5515';
        } else if (selectedInsuranceType == 'Comprehensive'.tr()) {
          productCode = '5520';
        } else {
          productCode = '5515';
        }
        final selectedCovers = motorProvider.selectedAdditionalCovers;
        final additionalCovers = _getAdditionalCoversForProduct(
          premiumData,
          productCode,
        );
        final selectedAdditionalCovers =
            additionalCovers
                .where((cover) => selectedCovers.contains(cover.coverCode))
                .toList();
        if (additionalCovers.isEmpty) return const SizedBox.shrink();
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
                Row(
                  children: [
                    Icon(
                      Icons.add_circle_outline,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Additional Covers',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (selectedAdditionalCovers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'No additional covers selected',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  )
                else
                  ...selectedAdditionalCovers.map((cover) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              cover.coverDescription ?? 'Additional Cover',
                              style: Theme.of(
                                context,
                              ).textTheme.bodyMedium?.copyWith(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            _formatAmount(
                              (cover.price ?? 0.0) + (cover.vatAmount ?? 0.0),
                            ),
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _buildPromoCodeSection(BuildContext context) {
    return const _PromoCodeSection();
  }
  Widget _buildStickyFooter(BuildContext context) {
    return Consumer<MotorInsuranceProvider>(
      builder: (context, motorProvider, _) {
        final selectedInsuranceType = motorProvider.selectedInsuranceType;
        final hasSelection =
            selectedInsuranceType != null && selectedInsuranceType.isNotEmpty;
        return Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            boxShadow: [
              BoxShadow(
                color: AppColors.shadowMedium,
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: SafeArea(
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed:
                    hasSelection
                        ? () {
                          _handlePurchase(context, selectedInsuranceType);
                        }
                        : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                  disabledBackgroundColor: AppColors.disabled,
                ),
                child: Text(
                  'Proceed',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildApplyButton(BuildContext context) {
    return Consumer<MotorInsuranceProvider>(
      builder: (context, motorProvider, _) {
        return SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed:
                motorProvider.isLoadingPremium
                    ? null
                    : () async {
                      final languageProvider = Provider.of<LanguageProvider>(
                        context,
                        listen: false,
                      );
                      final promoCode = motorProvider.promoCode;
                      if (promoCode == null || promoCode.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Please enter a promo code'.tr()),
                            backgroundColor: AppColors.error,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                        return;
                      }
                      final success = await motorProvider.refreshPremium();
                      if (context.mounted) {
                        final promoDiscAmount = motorProvider.promoDiscAmount;
                        final isPromoValid = motorProvider.isPromoCodeValid;
                        AppLogger.d(
                          '✅ [PREMIUM_DETAILS] Premium updated after promo code apply',
                        );
                        AppLogger.d('   - PromoDiscAmount: $promoDiscAmount');
                        AppLogger.d('   - IsPromoValid: $isPromoValid');
                        AppLogger.d(
                          '   - Gross Premium: ${motorProvider.premiumData?.grossPremium}',
                        );
                        AppLogger.d(
                          '   - Total Including VAT: ${motorProvider.premiumData?.totalIncludingVat}',
                        );
                        if (success &&
                            isPromoValid == true &&
                            promoDiscAmount > 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Promo code applied successfully'.tr(),
                              ),
                              backgroundColor: AppColors.success,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                        } else if (promoDiscAmount == 0 &&
                            isPromoValid == false) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Promo code not valid'.tr()),
                              backgroundColor: AppColors.error,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                        } else {
                          final error = motorProvider.error ?? '';
                          final errorMessage =
                              error.isNotEmpty
                                  ? error
                                  : 'Failed to apply promo code'.tr();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(errorMessage),
                              backgroundColor: AppColors.error,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          );
                        }
                      }
                    },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              disabledBackgroundColor: AppColors.disabled,
              elevation: 2,
            ),
            icon:
                motorProvider.isLoadingPremium
                    ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                    : const Icon(Icons.check_circle_outline, size: 20),
            label: Text(
              motorProvider.isLoadingPremium
                  ? 'Applying...'
                  : 'Apply Promo Code',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      },
    );
  }
  void _handlePurchase(BuildContext context, String insuranceType) {
    final motorProvider = Provider.of<MotorInsuranceProvider>(
      context,
      listen: false,
    );
    motorProvider.setSelectedInsuranceType(insuranceType);
    final productCode = insuranceType == 'TPL' ? '5515' : '5520';
    final surplusAmount = motorProvider.surplusAmount ?? 0.0;
    if (surplusAmount > 0 && !motorProvider.getSurplusUsed(productCode)) {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text('Surplus Available'.tr()),
              content: Text(
                'Surplus is available. Do you want to apply the surplus? If yes, please click on the View More option.'
                    .tr(),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _performNavigation(context, insuranceType, motorProvider);
                  },
                  child: Text('NO'.tr()),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    final productCode =
                        insuranceType == 'TPL' ? '5515' : '5520';
                    final premiumData = motorProvider.premiumData;
                    if (premiumData != null) {
                      final cardData = _extractPremiumData(
                        premiumData,
                        productCode,
                        motorProvider.selectedAdditionalCovers,
                      );
                      if (cardData != null) {
                        _showPremiumDetailsSheet(
                          context,
                          cardData,
                          productCode,
                          insuranceType,
                          premiumData,
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: Text('YES'.tr()),
                ),
              ],
            ),
      );
      return;
    }
    _performNavigation(context, insuranceType, motorProvider);
  }
  void _showConfirmPurchaseDialog(
    BuildContext context,
    String insuranceType,
    MotorInsuranceProvider motorProvider,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text('Confirm Purchase'.tr()),
            content: Text(
              'Are you sure you want to purchase $insuranceType insurance?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Cancel'.tr()),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _handlePurchaseWithApiCall(
                    context,
                    insuranceType,
                    motorProvider,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: Text('Confirm'.tr()),
              ),
            ],
          ),
    );
  }
  void _dismissConfirmingDialog(BuildContext? dialogContext) {
    if (dialogContext != null && mounted) {
      try {
        final navigator = Navigator.of(dialogContext, rootNavigator: true);
        if (navigator.canPop()) {
          navigator.pop();
          AppLogger.d('✅ [PREMIUM_DETAILS] Dismissed confirming dialog');
        }
      } catch (e) {
        AppLogger.d(
          '⚠️ [PREMIUM_DETAILS] Error dismissing confirming dialog: $e',
        );
      }
    }
  }
  void _performNavigation(
    BuildContext context,
    String insuranceType,
    MotorInsuranceProvider motorProvider,
  ) {
    final motorDetailsProvider = Provider.of<MotorDetailsProvider>(
      context,
      listen: false,
    );
    if (motorProvider.motorDetails != null) {
      motorDetailsProvider.setMotorDetails(motorProvider.motorDetails);
      AppLogger.d('✅ [PREMIUM_DETAILS] Synced motor details before payment');
    }
    AppLogger.d(
      '✅ [PREMIUM_DETAILS] Navigating to payment - Premium: ${motorProvider.premiumData?.totalIncludingVat}',
    );
    if (insuranceType == 'TPL' || insuranceType == 'TPL'.tr()) {
      context.push('/requirements-confirmed');
    } else {
      context.push('/uploads-information');
    }
  }
  Future<void> _handlePurchaseWithApiCall(
    BuildContext context,
    String insuranceType,
    MotorInsuranceProvider motorProvider,
  ) async {
    setState(() => _isInPurchaseFlow = true);
    final productCode =
        insuranceType == 'TPL' || insuranceType == 'TPL'.tr() ? '5515' : '5520';
    final navigationType = insuranceType;
    BuildContext? dialogContext;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        dialogContext = dialogCtx;
        return WillPopScope(
          onWillPop: () async => false,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text('Confirming Request...'.tr()),
              ],
            ),
          ),
        );
      },
    );
    VoidCallback? listener;
    bool dialogDismissed = false;
    listener = () {
      if (!motorProvider.isLoadingPremium &&
          _isInPurchaseFlow &&
          !dialogDismissed) {
        AppLogger.d(
          '🔄 [PREMIUM_DETAILS] isLoadingPremium became false, dismissing dialog',
        );
        dialogDismissed = true;
        _dismissConfirmingDialog(dialogContext);
        motorProvider.removeListener(listener!);
        if (mounted) {
          setState(() => _isInPurchaseFlow = false);
        }
      }
    };
    motorProvider.addListener(listener);
    Future.delayed(const Duration(seconds: 30), () {
      if (!dialogDismissed && _isInPurchaseFlow) {
        AppLogger.d(
          '⚠️ [PREMIUM_DETAILS] Timeout reached, forcing dialog dismissal',
        );
        dialogDismissed = true;
        _dismissConfirmingDialog(dialogContext);
        motorProvider.removeListener(listener!);
        if (mounted) {
          setState(() => _isInPurchaseFlow = false);
        }
      }
    });
    try {
      AppLogger.d(
        '🔄 [PREMIUM_DETAILS] Calling refreshPremium with productCode: $productCode',
      );
      final success = await motorProvider.refreshPremium(
        productCode: productCode,
      );
      if (!dialogDismissed) {
        AppLogger.d(
          '🔄 [PREMIUM_DETAILS] Manually dismissing dialog after refreshPremium completed',
        );
        dialogDismissed = true;
        _dismissConfirmingDialog(dialogContext);
        motorProvider.removeListener(listener);
        if (mounted) {
          setState(() => _isInPurchaseFlow = false);
        }
      }
      if (!context.mounted) {
        if (!dialogDismissed) {
          motorProvider.removeListener(listener);
        }
        setState(() => _isInPurchaseFlow = false);
        return;
      }
      if (success) {
        AppLogger.d(
          '✅ [PREMIUM_DETAILS] Premium refreshed successfully, navigating to next screen',
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && context.mounted) {
            _performNavigation(context, navigationType, motorProvider);
          }
        });
      } else {
        final errorMessage =
            motorProvider.error ??
            'Failed to update premium. Please try again.'.tr();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      AppLogger.d('❌ [PREMIUM_DETAILS] Error calling refreshPremium: $e');
      if (!dialogDismissed) {
        motorProvider.removeListener(listener);
      }
      if (!dialogDismissed) {
        _dismissConfirmingDialog(dialogContext);
      }
      if (!context.mounted) {
        setState(() => _isInPurchaseFlow = false);
        return;
      }
      setState(() => _isInPurchaseFlow = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${'Failed to update premium:'.tr()} ${e.toString()}'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
  PremiumCardData? _extractPremiumData(
    MotorPremiumData premiumData,
    String productCode,
    Set<String> selectedAdditionalCovers,
  ) {
    final PremiumDetails? productDetails =
        productCode == '5515'
            ? premiumData.tplPremiumDetails
            : premiumData.compPremiumDetails;
    if (productDetails == null) {
      AppLogger.d(
        '⚠️ [PREMIUM_DETAILS] No PremiumDetails found for ProductCode $productCode',
      );
      return null;
    }
    double grossPremium = 0.0;
    final mandatoryCovers = _getMandatoryCovers(premiumData);
    for (var cover in mandatoryCovers) {
      if (cover.productCode == productCode) {
        grossPremium += (cover.price ?? 0.0);
      }
    }
    AppLogger.d(
      '✅ [PREMIUM_DETAILS] Using API data for ProductCode $productCode:',
    );
    AppLogger.d('   - Gross Premium (sum of cover prices): $grossPremium');
    AppLogger.d('   - NCD Amount: ${productDetails.ncdAmount}');
    AppLogger.d('   - NCD Percentage: ${productDetails.ncdPercentage}%');
    AppLogger.d('   - User Discount: ${productDetails.userDiscountAmount}');
    AppLogger.d('   - Promo Discount: ${productDetails.promoDiscountAmount}');
    AppLogger.d('   - LD Amount: ${productDetails.ldAmount}');
    AppLogger.d('   - VAT Amount: ${productDetails.vatAmount}');
    AppLogger.d(
      '   - Total Amount (Including VAT): ${productDetails.totalAmount}',
    );
    return PremiumCardData(
      grossPremium: grossPremium.clamp(0.0, double.infinity),
      ncdAmount: (productDetails.ncdAmount ?? 0.0).clamp(0.0, double.infinity),
      ncdPercentage: productDetails.ncdPercentage,
      totalExcludingVat: (productDetails.amountExcVat ?? 0.0).clamp(
        0.0,
        double.infinity,
      ),
      vatAmount: (productDetails.vatAmount ?? 0.0).clamp(0.0, double.infinity),
      totalIncludingVat: (productDetails.totalAmount ?? 0.0).clamp(
        0.0,
        double.infinity,
      ),
    );
  }
  List<CoverInfo> _getMandatoryCovers(MotorPremiumData premiumData) {
    if (premiumData.mandatoryCovers != null &&
        premiumData.mandatoryCovers!.isNotEmpty) {
      return premiumData.mandatoryCovers!;
    }
    try {
      final rawData = premiumData.rawData;
      if (rawData != null && rawData['MandatoryCoversInfo'.tr()] != null) {
        final coversList = rawData['MandatoryCoversInfo'.tr()];
        if (coversList is List) {
          final List<CoverInfo> result = [];
          for (var item in coversList) {
            try {
              if (item is CoverInfo) {
                result.add(item);
              } else if (item is Map) {
                final coverMap = <String, dynamic>{};
                (item).forEach((key, value) {
                  coverMap[key.toString()] = value;
                });
                result.add(CoverInfo.fromJson(coverMap));
              }
            } catch (e) {}
          }
          return result;
        }
      }
    } catch (e) {}
    return [];
  }
  List<CoverInfo> _getAdditionalCoversForProduct(
    MotorPremiumData premiumData,
    String productCode,
  ) {
    if (premiumData.additionalCovers == null ||
        premiumData.additionalCovers!.isEmpty) {
      return [];
    }
    final filteredCovers =
        premiumData.additionalCovers!
            .where((cover) => cover.productCode == productCode)
            .toList();
    AppLogger.d(
      '🔍 [PREMIUM_DETAILS] Found ${filteredCovers.length} additional covers for ProductCode $productCode',
    );
    for (var cover in filteredCovers) {
      AppLogger.d(
        '   - ${cover.coverDescription}: Price=${cover.price}, VAT=${cover.vatAmount}',
      );
    }
    return filteredCovers;
  }
  List<CoverInfo> _getKeyBenefits(
    MotorPremiumData premiumData,
    String productCode,
  ) {
    final covers = _getMandatoryCovers(premiumData);
    final filteredCovers =
        covers.where((cover) => cover.productCode == productCode).toList();
    if (filteredCovers.isEmpty) {
      return [];
    }
    return filteredCovers;
  }
  String _formatAmount(double amount) {
    final displayAmount = amount < 0 ? 0.0 : amount;
    return '${displayAmount.toStringAsFixed(2)} SAR';
  }
  Widget _buildLoadingOverlay(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Material(
        type: MaterialType.transparency,
        child: Center(
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: AppColors.surface,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 60,
                    height: 60,
                    child: CircularProgressIndicator(
                      strokeWidth: 4,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Calculating premium...'.tr(),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Please wait while we process your request'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
class PremiumCardData {
  final double grossPremium;
  final double ncdAmount;
  final double? ncdPercentage;
  final double totalExcludingVat;
  final double vatAmount;
  final double totalIncludingVat;
  PremiumCardData({
    required this.grossPremium,
    required this.ncdAmount,
    this.ncdPercentage,
    required this.totalExcludingVat,
    required this.vatAmount,
    required this.totalIncludingVat,
  });
}
class _PremiumCard extends StatelessWidget {
  final PremiumCardData data;
  final String badgeLabel;
  final Color badgeColor;
  final String productCode;
  final MotorPremiumData? premiumData;
  final VoidCallback onViewMore;
  final bool isSelected;
  final List<CoverInfo> Function(String)? getKeyBenefits;
  final String Function(double) formatAmount;
  const _PremiumCard({
    super.key,
    required this.data,
    required this.badgeLabel,
    required this.badgeColor,
    required this.productCode,
    required this.premiumData,
    required this.onViewMore,
    required this.isSelected,
    required this.formatAmount,
    this.getKeyBenefits,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final keyBenefits =
        getKeyBenefits != null ? getKeyBenefits!(productCode) : <CoverInfo>[];
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? badgeColor : AppColors.border,
          width: isSelected ? 3.0 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color:
                isSelected
                    ? badgeColor.withOpacity(0.2)
                    : AppColors.shadowLight,
            blurRadius: isSelected ? 8 : 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          if (isSelected)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      badgeColor.withOpacity(0.06),
                      badgeColor.withOpacity(0.03),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? badgeColor : AppColors.border,
                              width: isSelected ? 2.5 : 2,
                            ),
                            color:
                                isSelected
                                    ? badgeColor.withOpacity(0.1)
                                    : Colors.transparent,
                          ),
                          child:
                              isSelected
                                  ? Center(
                                    child: Icon(
                                      Icons.check_circle,
                                      color: badgeColor,
                                      size: 20,
                                    ),
                                  )
                                  : null,
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: badgeColor.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            badgeLabel,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: badgeColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      isSelected ? 'Selected' : 'Tap to Select',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            isSelected ? badgeColor : AppColors.textSecondary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (keyBenefits.isNotEmpty) ...[
                  ...keyBenefits.map((cover) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle, color: badgeColor, size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              cover.coverDescription ?? 'Cover',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                                height: 1.4,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                ],
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total Price',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatAmount(data.totalIncludingVat),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: badgeColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'VAT',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatAmount(data.vatAmount),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton(
                    onPressed: onViewMore,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: badgeColor,
                      side: BorderSide(color: badgeColor, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'View More',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: badgeColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildBreakdownRow(
    BuildContext context,
    IconData icon,
    String label,
    String value, {
    bool isDiscount = false,
  }) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isVerySmall = constraints.maxWidth < 320;
        if (isVerySmall) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color:
                          isDiscount
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.textSecondary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color:
                          isDiscount
                              ? AppColors.success
                              : AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 42),
                child: Text(
                  value,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          );
        }
        return Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color:
                    isDiscount
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.textSecondary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                icon,
                size: 18,
                color: isDiscount ? AppColors.success : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
            Flexible(
              child: Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        );
      },
    );
  }
  String _formatAmount(double amount) {
    final displayAmount = amount < 0 ? 0.0 : amount;
    return '${displayAmount.toStringAsFixed(2)} SAR';
  }
}
class _PremiumDetailsBottomSheet extends StatefulWidget {
  final PremiumCardData cardData;
  final String productCode;
  final String insuranceType;
  final MotorPremiumData premiumData;
  final VoidCallback onPurchase;
  final List<CoverInfo> Function(String) getAdditionalCoversForProduct;
  final String Function(double) formatAmount;
  final Function()? onPremiumUpdated;
  const _PremiumDetailsBottomSheet({
    required this.cardData,
    required this.productCode,
    required this.insuranceType,
    required this.premiumData,
    required this.onPurchase,
    required this.getAdditionalCoversForProduct,
    required this.formatAmount,
    this.onPremiumUpdated,
  });
  @override
  State<_PremiumDetailsBottomSheet> createState() =>
      _PremiumDetailsBottomSheetState();
}
class _PremiumDetailsBottomSheetState
    extends State<_PremiumDetailsBottomSheet> {
  bool _isCoversExpanded = false;
  bool _isUpdatingPremium = false;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _additionalCoversKey = GlobalKey();
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<MotorInsuranceProvider>(
      builder: (context, motorProvider, _) {
        final theme = Theme.of(context);
        final badgeColor =
            widget.productCode == '5515'
                ? const Color(0xFF81C784)
                : const Color(0xFF4DB6AC);
        final latestPremiumData =
            motorProvider.premiumData ?? widget.premiumData;
        final allAdditionalCovers =
            latestPremiumData.additionalCovers
                ?.where((cover) => cover.productCode == widget.productCode)
                .toList() ??
            [];
        final allMandatoryCovers = latestPremiumData.mandatoryCovers ?? [];
        final mandatoryCoversForProduct =
            allMandatoryCovers
                .where((cover) => cover.productCode == widget.productCode)
                .toList();
        final selectedCovers = motorProvider.selectedAdditionalCovers;
        final additionalCovers =
            latestPremiumData.additionalCovers
                ?.where((cover) => cover.productCode == widget.productCode)
                .toList() ??
            [];
        final selectedAdditionalCovers =
            additionalCovers
                .where((cover) => selectedCovers.contains(cover.coverCode))
                .toList();
        final PremiumDetails? productPremiumDetails =
            widget.productCode == '5515'
                ? latestPremiumData.tplPremiumDetails
                : latestPremiumData.compPremiumDetails;
        double grossPremium = 0.0;
        final mandatoryCovers = latestPremiumData.mandatoryCovers ?? [];
        for (var cover in mandatoryCovers) {
          if (cover.productCode == widget.productCode) {
            grossPremium += (cover.price ?? 0.0);
          }
        }
        grossPremium = grossPremium.clamp(0.0, double.infinity);
        final double totalExcludingVat = (productPremiumDetails?.amountExcVat ??
                0.0)
            .clamp(0.0, double.infinity);
        final double vatAmount = (productPremiumDetails?.vatAmount ?? 0.0)
            .clamp(0.0, double.infinity);
        final double totalIncludingVat = (productPremiumDetails?.totalAmount ??
                (totalExcludingVat + vatAmount))
            .clamp(0.0, double.infinity);
        final double ncdAmount = (productPremiumDetails?.ncdAmount ?? 0.0)
            .clamp(0.0, double.infinity);
        final double? ncdPercentage = productPremiumDetails?.ncdPercentage;
        final double userDiscount =
            (productPremiumDetails?.userDiscountAmount ?? 0.0).clamp(
              0.0,
              double.infinity,
            );
        final double? userDiscountPercentage =
            productPremiumDetails?.userDiscountPer;
        final double promoDiscountAmount =
            (productPremiumDetails?.promoDiscountAmount ?? 0.0).clamp(
              0.0,
              double.infinity,
            );
        final double? promoDiscountPercentage =
            productPremiumDetails?.promoDiscountPer;
        final double? ldPercentage = productPremiumDetails?.ldPercentage;
        final double ldAmount = (productPremiumDetails?.ldAmount ?? 0.0).clamp(
          0.0,
          double.infinity,
        );
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewPadding.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${widget.insuranceType} Premium Details',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed:
                          (_isUpdatingPremium || motorProvider.isLoadingPremium)
                              ? null
                              : () async {
                                if (_isUpdatingPremium ||
                                    motorProvider.isLoadingPremium) {
                                  return;
                                }
                                Navigator.of(context).pop();
                              },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.border.withOpacity(0.5),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.productCode == '5515'
                                  ? 'TPL Price in SAR'.tr()
                                  : widget.productCode == '5520'
                                  ? 'Comprehensive Price in SAR'.tr()
                                  : 'Premium Details',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...mandatoryCoversForProduct.map((cover) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _buildBreakdownRow(
                                  context,
                                  Icons.shield_outlined,
                                  cover.coverDescription ?? 'Cover',
                                  widget.formatAmount(cover.price ?? 0.0),
                                ),
                              );
                            }),
                            if (selectedAdditionalCovers.isNotEmpty) ...[
                              ...selectedAdditionalCovers.map((cover) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _buildBreakdownRow(
                                    context,
                                    Icons.add_circle_outline,
                                    cover.coverDescription ??
                                        'Additional Cover'.tr(),
                                    widget.formatAmount(cover.price ?? 0.0),
                                  ),
                                );
                              }),
                            ],
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _buildBreakdownRow(
                                context,
                                Icons.percent_outlined,
                                'LD : ${ldPercentage != null ? '${ldPercentage.toStringAsFixed(2)}%' : '0.00%'}',
                                widget.formatAmount(ldAmount),
                                isDiscount: true,
                              ),
                            ),
                            Container(
                              height: 1,
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              color: AppColors.border.withOpacity(0.3),
                            ),
                            Builder(
                              builder: (context) {
                                double? productNcdPercentage;
                                for (var cover in mandatoryCoversForProduct) {
                                  if (productNcdPercentage == null &&
                                      (cover.ncdAmount ?? 0.0) > 0) {
                                    productNcdPercentage = cover.ncdPercent;
                                    break;
                                  }
                                }
                                final displayNcdPercentage =
                                    productNcdPercentage;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _buildBreakdownRow(
                                    context,
                                    Icons.percent_outlined,
                                    'NCD : ${displayNcdPercentage != null ? '${displayNcdPercentage.toStringAsFixed(0)}%' : ''}',
                                    widget.formatAmount(ncdAmount),
                                    isDiscount: true,
                                  ),
                                );
                              },
                            ),
                            Container(
                              height: 1,
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              color: AppColors.border.withOpacity(0.3),
                            ),
                            if (userDiscount > 0) ...[
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _buildBreakdownRow(
                                  context,
                                  Icons.discount_outlined,
                                  userDiscountPercentage != null
                                      ? 'User Discount : ${userDiscountPercentage.toStringAsFixed(0)}%'
                                      : 'User Discount',
                                  widget.formatAmount(userDiscount),
                                  isDiscount: true,
                                ),
                              ),
                              Container(
                                height: 1,
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                color: AppColors.border.withOpacity(0.3),
                              ),
                            ],
                            if (promoDiscountAmount > 0) ...[
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _buildBreakdownRow(
                                  context,
                                  Icons.local_offer_outlined,
                                  promoDiscountPercentage != null
                                      ? 'Promo Code Discount : ${promoDiscountPercentage.toStringAsFixed(0)}%'
                                      : 'Promo Code Discount',
                                  widget.formatAmount(promoDiscountAmount),
                                  isDiscount: true,
                                ),
                              ),
                              Container(
                                height: 1,
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                color: AppColors.border.withOpacity(0.3),
                              ),
                            ],
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _buildBreakdownRow(
                                context,
                                Icons.receipt_outlined,
                                'Total(Excluding VAT)',
                                widget.formatAmount(totalExcludingVat),
                              ),
                            ),
                            Container(
                              height: 1,
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              color: AppColors.border.withOpacity(0.3),
                            ),
                            _buildBreakdownRow(
                              context,
                              Icons.receipt_long_outlined,
                              'VAT : ${latestPremiumData.vatPercentage != null ? '${latestPremiumData.vatPercentage!.toStringAsFixed(0)}%' : '15%'}',
                              widget.formatAmount(vatAmount),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              badgeColor.withOpacity(0.15),
                              badgeColor.withOpacity(0.08),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: badgeColor.withOpacity(0.4),
                            width: 2,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: badgeColor.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.payments_outlined,
                                    color: badgeColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Total (Including VAT)',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              widget.formatAmount(totalIncludingVat),
                              style: theme.textTheme.titleLarge?.copyWith(
                                color: badgeColor,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (motorProvider.surplusAmount != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.border.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.payment_outlined,
                                    color: badgeColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Surplus Payment',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              CheckboxListTile(
                                contentPadding: EdgeInsets.zero,
                                title: Text(
                                  'Use surplus amount: ${widget.formatAmount(motorProvider.surplusAmount ?? 0.0)}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                value: motorProvider.getSurplusUsed(
                                  widget.productCode,
                                ),
                                onChanged: (value) async {
                                  motorProvider.setSurplusUsed(
                                    value ?? false,
                                    widget.productCode,
                                  );
                                  if (context.mounted) {
                                    setState(() {
                                      _isUpdatingPremium = true;
                                    });
                                    final success = await motorProvider
                                        .refreshPremium(
                                          productCode: widget.productCode,
                                        );
                                    if (context.mounted) {
                                      setState(() {
                                        _isUpdatingPremium = false;
                                      });
                                      if (success) {
                                        AppLogger.d(
                                          '✅ [PREMIUM_DETAILS] Premium auto-updated after surplus toggle for ${widget.productCode} - Total: ${motorProvider.premiumData?.totalIncludingVat}',
                                        );
                                        if (widget.onPremiumUpdated != null) {
                                          widget.onPremiumUpdated!();
                                        }
                                        setState(() {});
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Premium updated successfully'
                                                  .tr(),
                                            ),
                                            backgroundColor: AppColors.success,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              motorProvider.error ??
                                                  'Failed to update premium'
                                                      .tr(),
                                            ),
                                            backgroundColor: AppColors.error,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                        );
                                        motorProvider.setSurplusUsed(
                                          !(value ?? false),
                                          widget.productCode,
                                        );
                                      }
                                    }
                                  }
                                },
                                activeColor: badgeColor,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              ),
                              if (motorProvider.isLoadingPremium ||
                                  _isUpdatingPremium)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Row(
                                    children: [
                                      const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Updating premium...',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: AppColors.textSecondary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      if (motorProvider.surplusAmount != null)
                        const SizedBox(height: 12),
                      if (allAdditionalCovers.isNotEmpty ||
                          (latestPremiumData.additionalCovers?.isNotEmpty ??
                              false))
                        Container(
                          key: _additionalCoversKey,
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.border.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              InkWell(
                                onTap: () {
                                  final wasExpanded = _isCoversExpanded;
                                  final willBeExpanded = !wasExpanded;
                                  setState(() {
                                    _isCoversExpanded = willBeExpanded;
                                  });
                                  if (willBeExpanded) {
                                    WidgetsBinding.instance
                                        .addPostFrameCallback((_) {
                                          if (mounted &&
                                              _additionalCoversKey
                                                      .currentContext !=
                                                  null) {
                                            Scrollable.ensureVisible(
                                              _additionalCoversKey
                                                  .currentContext!,
                                              duration: const Duration(
                                                milliseconds: 300,
                                              ),
                                              curve: Curves.easeInOut,
                                              alignment: 0.1,
                                            );
                                          }
                                        });
                                  }
                                },
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.add_circle_outline,
                                            color: badgeColor,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            'Additional Covers',
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.textPrimary,
                                                ),
                                          ),
                                          if (selectedAdditionalCovers
                                              .isNotEmpty)
                                            Container(
                                              margin: const EdgeInsets.only(
                                                left: 8,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: badgeColor,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                '${selectedAdditionalCovers.length}',
                                                style: theme
                                                    .textTheme
                                                    .labelSmall
                                                    ?.copyWith(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      Icon(
                                        _isCoversExpanded
                                            ? Icons.expand_less
                                            : Icons.expand_more,
                                        color: AppColors.textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (_isCoversExpanded) ...[
                                const Divider(height: 1),
                                ...allAdditionalCovers.map((cover) {
                                  final isSelected = selectedCovers.contains(
                                    cover.coverCode,
                                  );
                                  return CheckboxListTile(
                                    dense: true,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    title: Text(
                                      cover.coverDescription ?? 'Cover',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                    subtitle: Text(
                                      widget.formatAmount(cover.price ?? 0.0),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: badgeColor,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    value: isSelected,
                                    onChanged: (value) async {
                                      motorProvider.toggleAdditionalCover(
                                        cover.coverCode ?? '',
                                      );
                                      if (context.mounted) {
                                        setState(() {
                                          _isUpdatingPremium = true;
                                        });
                                        final success = await motorProvider
                                            .refreshPremium(
                                              productCode: widget.productCode,
                                            );
                                        if (context.mounted) {
                                          setState(() {
                                            _isUpdatingPremium = false;
                                          });
                                          if (success) {
                                            AppLogger.d(
                                              '✅ [PREMIUM_DETAILS] Premium auto-updated after additional cover toggle - Total: ${motorProvider.premiumData?.totalIncludingVat}',
                                            );
                                            if (widget.onPremiumUpdated !=
                                                null) {
                                              widget.onPremiumUpdated!();
                                            }
                                            setState(() {});
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  'Premium updated successfully'
                                                      .tr(),
                                                ),
                                                backgroundColor:
                                                    AppColors.success,
                                                behavior:
                                                    SnackBarBehavior.floating,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                            );
                                          } else {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  motorProvider.error ??
                                                      'Failed to update premium'
                                                          .tr(),
                                                ),
                                                backgroundColor:
                                                    AppColors.error,
                                                behavior:
                                                    SnackBarBehavior.floating,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                            );
                                            motorProvider.toggleAdditionalCover(
                                              cover.coverCode ?? '',
                                            );
                                          }
                                        }
                                      }
                                    },
                                  );
                                }),
                              ],
                            ],
                          ),
                        ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            if (!_isUpdatingPremium &&
                                !motorProvider.isLoadingPremium) {
                              widget.onPurchase();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 3,
                            shadowColor: AppColors.primary.withOpacity(0.4),
                          ),
                          icon: const Icon(Icons.shopping_cart, size: 20),
                          label: Text(
                            'Purchase',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
  Widget _buildBreakdownRow(
    BuildContext context,
    IconData icon,
    String label,
    String value, {
    bool isDiscount = false,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color:
                isDiscount
                    ? AppColors.success.withOpacity(0.1)
                    : AppColors.textSecondary.withOpacity(0.08),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(
            icon,
            size: 18,
            color: isDiscount ? AppColors.success : AppColors.textSecondary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
class _PromoCodeSection extends StatefulWidget {
  const _PromoCodeSection();
  @override
  State<_PromoCodeSection> createState() => _PromoCodeSectionState();
}
class _PromoCodeSectionState extends State<_PromoCodeSection> {
  late TextEditingController _promoCodeController;
  @override
  void initState() {
    super.initState();
    _promoCodeController = TextEditingController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final motorProvider = Provider.of<MotorInsuranceProvider>(
          context,
          listen: false,
        );
        final promoCode = motorProvider.promoCode;
        final isPromoValid = motorProvider.isPromoCodeValid;
        if (promoCode != null && promoCode.isNotEmpty) {
          _promoCodeController.text = promoCode;
        }
      }
    });
  }
  @override
  void dispose() {
    _promoCodeController.dispose();
    super.dispose();
  }
  Future<void> _removePromoCode() async {
    final motorProvider = Provider.of<MotorInsuranceProvider>(
      context,
      listen: false,
    );
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final success = await motorProvider.removePromoCode();
    if (!mounted) return;
    setState(() {
      _promoCodeController.clear();
    });
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Promo code removed successfully'.tr()),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer<MotorInsuranceProvider>(
      builder: (context, motorProvider, _) {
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
                Row(
                  children: [
                    Icon(
                      Icons.local_offer_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Promo Code',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (motorProvider.promoCode != null &&
                    motorProvider.promoCode!.isNotEmpty &&
                    motorProvider.isPromoCodeValid == true)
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
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                motorProvider.promoCode!,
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
                        TextButton(
                          onPressed:
                              motorProvider.isLoadingPremium
                                  ? null
                                  : _removePromoCode,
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
                            'Remove'.tr(),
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
                  TextField(
                    controller: _promoCodeController,
                    decoration: InputDecoration(
                      hintText: 'Enter your promo code'.tr(),
                      prefixIcon: Icon(
                        Icons.card_giftcard,
                        color: AppColors.textSecondary,
                      ),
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
                        borderSide: BorderSide(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      filled: true,
                      fillColor: AppColors.background,
                    ),
                    onChanged: (value) {
                      motorProvider.setPromoCode(value);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}