import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/medical_provider.dart';
import '../../core/providers/endorsements_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../../core/utils/url_launcher_helper.dart';
import '../widgets/language_toggle_button.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/utils/app_logger.dart';
class MemberAdditionQuotationScreen extends StatefulWidget {
  const MemberAdditionQuotationScreen({super.key});
  @override
  State<MemberAdditionQuotationScreen> createState() =>
      _MemberAdditionQuotationScreenState();
}
class _MemberAdditionQuotationScreenState
    extends State<MemberAdditionQuotationScreen> {
  String? _policyNo;
  String? _endorsementNo;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uri = GoRouterState.of(context).uri;
      _policyNo = uri.queryParameters['policyNo'];
      _endorsementNo = uri.queryParameters['endorsementNo'];
      AppLogger.d(
        '🔍 [MEMBER_ADDITION_QUOTATION] initState - policyNo: $_policyNo, endorsementNo: $_endorsementNo',
      );
      _loadPremiumDetails();
    });
  }
  Future<void> _loadPremiumDetails() async {
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    if (_policyNo != null && _endorsementNo != null) {
      AppLogger.d(
        '🔍 [MEMBER_ADDITION_QUOTATION] Loading premium for Policy: $_policyNo, Endorsement: $_endorsementNo',
      );
      final success = await medicalProvider.premiumDetailsEndOnly(
        _policyNo!,
        _endorsementNo!,
      );
      if (mounted) {
        setState(() {});
        if (success) {
          AppLogger.d('✅ [MEMBER_ADDITION_QUOTATION] Premium loaded successfully');
        } else {
          AppLogger.d(
            '❌ [MEMBER_ADDITION_QUOTATION] Failed to load premium: ${medicalProvider.error}',
          );
        }
      }
    }
  }
  Future<void> _openNetworkBenefits(MedicalProvider medicalProvider) async {
    final networkPrintLink = medicalProvider.premiumDetails?.networkPrintLink;
    if (networkPrintLink == null || networkPrintLink.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Network benefits link is not available'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }
    try {
      await UrlLauncherHelper.launchUrl(networkPrintLink);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening network benefits: $e'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  void _showMemberPricesDialog(MedicalProvider medicalProvider) {
    showDialog(
      context: context,
      builder:
          (context) => _MemberPricesDialog(medicalProvider: medicalProvider),
    );
  }
  void _showTermsAndConditionsDialog() {
    showDialog(
      context: context,
      builder: (context) => _TermsAndConditionsDialog(),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, MedicalProvider>(
      builder: (
        context,
        languageProvider,
        themeProvider,
        medicalProvider,
        child,
      ) {
        final isArabic = languageProvider.locale.languageCode == 'ar';
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                NavigationHelper.safePop(
                  context,
                  fallbackRoute:
                      '/endorsements/member-addition?policyNo=$_policyNo',
                );
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.background,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed:
                      () => NavigationHelper.safePop(
                        context,
                        fallbackRoute:
                            '/endorsements/member-addition?policyNo=$_policyNo',
                      ),
                ),
                title: Text('Quotation'.tr()),
                actions: const [LanguageToggleButton()],
              ),
              body: SafeArea(
                bottom: true,
                child: Consumer<EndorsementsProvider>(
                  builder: (context, endorsementsProvider, child) {
                    return endorsementsProvider.isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : Column(
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment:
                                      RtlHelper.getCrossAxisAlignment(context),
                                  children: [
                                    _buildSectionHeader(
                                      'Quotation Details'.tr(),
                                      Icons.receipt_long,
                                    ),
                                    const SizedBox(height: 24),
                                    _buildPremiumDetailsCard(medicalProvider),
                                    const SizedBox(height: 24),
                                    _buildActionButtonsSection(medicalProvider),
                                  ],
                                ),
                              ),
                            ),
                            _buildNavigationButtons(
                              context,
                              medicalProvider,
                              endorsementsProvider,
                            ),
                          ],
                        );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildSectionHeader(String title, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildPremiumDetailsCard(MedicalProvider medicalProvider) {
    final premium = medicalProvider.premiumDetails?.premiumDetails;
    final gross = premium?.gross ?? 0.0;
    final discountPer = premium?.discountPer ?? 0.0;
    final discount = premium?.discount ?? 0.0;
    final vat = premium?.vat ?? 0.0;
    final totalPremium = premium?.totalPremium ?? 0.0;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_balance_wallet, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'Premium Details',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildPremiumRow('Gross Premium', gross),
            const Divider(height: 24),
            if (discount > 0) ...[
              _buildPremiumRow(
                'Discount (${discountPer.toStringAsFixed(1)}%)',
                -discount,
                isDiscount: true,
              ),
              const Divider(height: 24),
            ],
            _buildPremiumRow('Value Added Tax (VAT)'.tr(), vat),
            const Divider(height: 2, thickness: 2),
            const SizedBox(height: 8),
            _buildPremiumRow('Total Amount', totalPremium, isTotal: true),
          ],
        ),
      ),
    );
  }
  Widget _buildPremiumRow(
    String label,
    double amount, {
    bool isTotal = false,
    bool isDiscount = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isDiscount ? AppColors.success : null,
          ),
        ),
        Text(
          '${amount.toStringAsFixed(2)} SAR',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color:
                isTotal
                    ? AppColors.primary
                    : (isDiscount ? AppColors.success : null),
          ),
        ),
      ],
    );
  }
  Widget _buildActionButtonsSection(MedicalProvider medicalProvider) {
    final isArabic =
        Provider.of<LanguageProvider>(
          context,
          listen: false,
        ).locale.languageCode ==
        'ar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _openNetworkBenefits(medicalProvider),
            icon: const Icon(Icons.location_city),
            label: Text('Network Benefits'.tr()),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => _showMemberPricesDialog(medicalProvider),
            icon: const Icon(Icons.people),
            label: Text('Member Prices'.tr()),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _showTermsAndConditionsDialog,
            icon: const Icon(Icons.description),
            label: Text('Terms and Conditions'.tr()),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
  Widget _buildNavigationButtons(
    BuildContext context,
    MedicalProvider medicalProvider,
    EndorsementsProvider endorsementsProvider,
  ) {
    final isArabic =
        Provider.of<LanguageProvider>(
          context,
          listen: false,
        ).locale.languageCode ==
        'ar';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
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
                    fallbackRoute:
                        '/endorsements/member-addition?policyNo=$_policyNo',
                  ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text('Back'.tr()),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed:
                  endorsementsProvider.isLoading
                      ? null
                      : () async {
                        if (_policyNo == null ||
                            _policyNo!.isEmpty ||
                            _endorsementNo == null ||
                            _endorsementNo!.isEmpty) {
                          AppLogger.d(
                            '❌ [MEMBER_ADDITION_QUOTATION] Missing identifiers - policyNo: $_policyNo, endorsementNo: $_endorsementNo',
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Policy number or endorsement number is missing'
                                    .tr(),
                              ),
                              backgroundColor: AppColors.error,
                            ),
                          );
                          return;
                        }
                        final checkSuccess = await medicalProvider
                            .checkHdfCaseOnly(_policyNo!, _endorsementNo!);
                        if (!mounted) return;
                        final statusCode =
                            medicalProvider.checkHdfCaseResponse?.statusCode ??
                            '';
                        final isStatusSuccess =
                            statusCode.toUpperCase() == 'S' && checkSuccess;
                        if (!isStatusSuccess) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                medicalProvider.error ??
                                    'Health declaration check failed'.tr(),
                              ),
                              backgroundColor: AppColors.error,
                            ),
                          );
                          context.go(
                            '/endorsements/medical-requests?policyNo=$_policyNo',
                          );
                          return;
                        }
                        final premium =
                            medicalProvider.premiumDetails?.premiumDetails;
                        final totalPremium = premium?.totalPremium ?? 0.0;
                        final authProvider = Provider.of<AuthProvider>(
                          context,
                          listen: false,
                        );
                        final mobileNumber = authProvider.user?.mobileNo;
                        final email = authProvider.user?.emailId;
                        final paymentData = {
                          'type': 'Endorsement',
                          'lob': 'Medical',
                          'policyNo': _policyNo!,
                          'endorsementNo': _endorsementNo!,
                          'amount': totalPremium.toString(),
                          'mobileNumber': mobileNumber,
                          'email': email,
                        };
                        AppLogger.d(
                          '🔍 [MEMBER_ADDITION_QUOTATION] Navigating to payment with data: $paymentData',
                        );
                        context.push('/payment', extra: paymentData);
                      },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child:
                  endorsementsProvider.isLoading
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
                      : Text('Next'.tr()),
            ),
          ),
        ],
      ),
    );
  }
}
class _MemberPricesDialog extends StatelessWidget {
  final MedicalProvider medicalProvider;
  const _MemberPricesDialog({required this.medicalProvider});
  @override
  Widget build(BuildContext context) {
    final memberPremium = medicalProvider.premiumDetails?.memberPremium ?? [];
    final isArabic =
        Provider.of<LanguageProvider>(
          context,
          listen: false,
        ).locale.languageCode ==
        'ar';
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Member Prices'.tr(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child:
                  memberPremium.isEmpty
                      ? Center(
                        child: Text('No member price details available'.tr()),
                      )
                      : ListView.builder(
                        shrinkWrap: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: memberPremium.length,
                        itemBuilder: (context, index) {
                          final premium = memberPremium[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    premium.memberName ?? 'Member ${index + 1}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildMemberDetailRow(
                                    context,
                                    'Member Type'.tr(),
                                    premium.memberType ?? 'N/A',
                                  ),
                                  _buildMemberDetailRow(
                                    context,
                                    'Identity Number'.tr(),
                                    premium.identityNo ?? 'N/A',
                                  ),
                                  _buildMemberDetailRow(
                                    context,
                                    'Class Name'.tr(),
                                    premium.className ?? 'N/A',
                                  ),
                                  _buildMemberDetailRow(
                                    context,
                                    'Gross'.tr(),
                                    premium.gross != null
                                        ? '${premium.gross!.toStringAsFixed(2)} SAR'
                                        : 'N/A',
                                  ),
                                  _buildMemberDetailRow(
                                    context,
                                    'VAT'.tr(),
                                    premium.vat != null
                                        ? '${premium.vat!.toStringAsFixed(2)} SAR'
                                        : 'N/A',
                                  ),
                                  _buildMemberDetailRow(
                                    context,
                                    'Total'.tr(),
                                    premium.total != null
                                        ? '${premium.total!.toStringAsFixed(2)} SAR'
                                        : 'N/A',
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildMemberDetailRow(
    BuildContext context,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
class _TermsAndConditionsDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isArabic =
        Provider.of<LanguageProvider>(
          context,
          listen: false,
        ).locale.languageCode ==
        'ar';
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Terms and Conditions'.tr(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Please read the terms and conditions carefully before proceeding.'
                      .tr(),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text('Agree'.tr()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}