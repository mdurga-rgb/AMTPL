import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'dart:io' if (dart.library.html) '../claims/file_stub.dart';
import 'package:path_provider/path_provider.dart'
    if (dart.library.html) '../claims/path_provider_stub.dart';
import 'package:open_file/open_file.dart'
    if (dart.library.html) '../claims/open_file_stub.dart'
    show OpenFile, ResultType;
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/medical_provider.dart';
import '../../models/medical/medical_member_response.dart';
import '../../config/theme.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/app_logger.dart';
import '../../core/utils/navigation_helper.dart';
import '../../core/utils/url_launcher_helper.dart';
import '../widgets/language_toggle_button.dart';
import '../claims/pdf_download_helper.dart';
import 'download_helper_stub.dart'
    if (dart.library.html) 'download_helper_web.dart'
    as download_helper;
import 'package:easy_localization/easy_localization.dart';
class MedicalQuotationScreen extends StatefulWidget {
  const MedicalQuotationScreen({super.key});
  @override
  State<MedicalQuotationScreen> createState() => _MedicalQuotationScreenState();
}
class _MedicalQuotationScreenState extends State<MedicalQuotationScreen> {
  bool _hasLoadedOnce = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPremiumDetails();
      _hasLoadedOnce = true;
    });
  }
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasLoadedOnce && mounted) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          _loadPremiumDetails();
        }
      });
    }
  }
  Future<void> _loadPremiumDetails() async {
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    if (medicalProvider.quotationId != null &&
        !medicalProvider.isLoadingPremium) {
      AppLogger.d(
        '🔍 [QUOTATION_SCREEN] Loading premium details for QuotationId: ${medicalProvider.quotationId}',
      );
      final success = await medicalProvider.loadPremiumDetails();
      if (mounted) {
        setState(() {});
        if (success) {
          AppLogger.d(
            '✅ [QUOTATION_SCREEN] Premium details loaded successfully',
          );
        } else {
          AppLogger.d(
            '❌ [QUOTATION_SCREEN] Failed to load premium details: ${medicalProvider.error}',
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
      builder:
          (context) => _TermsAndConditionsDialog(
            onDownload: _downloadTermsAndConditionsPDF,
          ),
    );
  }
  Future<void> _downloadTermsAndConditionsPDF() async {
    try {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(child: Text('Loading PDF...'.tr())),
              ],
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
      final ByteData data = await rootBundle.load(
        'assets/SGR_Shaheen_Booklet (1).pdf',
      );
      final Uint8List bytes = data.buffer.asUint8List();
      if (kIsWeb) {
        PdfDownloadHelper.downloadPDF(bytes, 'SGR_Shaheen_Booklet.pdf');
        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('PDF download started'.tr()),
              backgroundColor: AppColors.statusActive,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/SGR_Shaheen_Booklet.pdf');
        await file.writeAsBytes(bytes);
        final result = await OpenFile.open(file.path);
        if (mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          if (result.type != ResultType.done) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to open PDF: ${result.message}'.tr()),
                backgroundColor: AppColors.error,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('PDF opened successfully'.tr()),
                backgroundColor: AppColors.statusActive,
                duration: const Duration(seconds: 2),
              ),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading PDF: ${e.toString()}'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  List<String> _validateMemberPrices(MedicalProvider medicalProvider) {
    final memberPremiums = medicalProvider.premiumDetails?.memberPremium ?? [];
    if (memberPremiums.isEmpty) {
      return ['No member premium details available'];
    }
    final membersWithZeroValues = <String>[];
    for (final premium in memberPremiums) {
      final gross = premium.gross;
      final vat = premium.vat;
      final total = premium.total;
      if ((gross != null && gross == 0.0) ||
          (vat != null && vat == 0.0) ||
          (total != null && total == 0.0)) {
        final memberIdentifier =
            premium.memberName?.isNotEmpty == true
                ? premium.memberName!
                : (premium.identityNo?.isNotEmpty == true
                    ? 'Member ${premium.identityNo}'
                    : 'Member');
        membersWithZeroValues.add(memberIdentifier);
      }
    }
    return membersWithZeroValues;
  }
  void _handleNextButton(MedicalProvider medicalProvider) {
    final membersWithZeroValues = _validateMemberPrices(medicalProvider);
    if (membersWithZeroValues.isNotEmpty) {
      final languageProvider = Provider.of<LanguageProvider>(
        context,
        listen: false,
      );
      final isArabic = languageProvider.locale.languageCode == 'ar';
      String errorMessage;
      if (membersWithZeroValues.length == 1) {
        if (membersWithZeroValues.first ==
            'No member premium details available') {
          errorMessage =
              isArabic
                  ? 'Member premium details are not available. Please check member details.'
                      .tr()
                  : 'Member premium details are not available. Please verify member details.';
        } else {
          errorMessage =
              isArabic
                  ? 'Member ${membersWithZeroValues.first} has zero values in total or VAT or total. Please check member details.'
                      .tr()
                  : 'Member ${membersWithZeroValues.first} has zero values for Gross, VAT, or Total. Please verify member details.';
        }
      } else {
        final memberList = membersWithZeroValues.join(', ');
        errorMessage =
            isArabic
                ? 'The following members have zero values: $memberList. Please check member details.'
                    .tr()
                : 'The following members have zero values: $memberList. Please verify member details.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 5),
        ),
      );
      return;
    }
    context.go('/medical-kyc');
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
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                final fallbackRoute =
                    medicalProvider.hasHdfBeenFilled
                        ? '/medical-health-declaration'
                        : '/medical-member-details';
                NavigationHelper.safePop(context, fallbackRoute: fallbackRoute);
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.background,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () {
                    final fallbackRoute =
                        medicalProvider.hasHdfBeenFilled
                            ? '/medical-health-declaration'
                            : '/medical-member-details';
                    NavigationHelper.safePop(
                      context,
                      fallbackRoute: fallbackRoute,
                    );
                  },
                ),
                title: Text('Quotation'.tr()),
                actions: const [LanguageToggleButton()],
              ),
              body: SafeArea(
                bottom: true,
                child:
                    medicalProvider.isLoadingPremium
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
                                    _buildProductInformationCard(
                                      medicalProvider,
                                    ),
                                    const SizedBox(height: 16),
                                    _buildPremiumDetailsCard(medicalProvider),
                                    const SizedBox(height: 24),
                                    _buildActionButtonsSection(medicalProvider),
                                  ],
                                ),
                              ),
                            ),
                            _buildNavigationButtons(context, medicalProvider),
                          ],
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
  String _parseAndFormatBenefitValue(String? description) {
    if (description == null || description.isEmpty) {
      return 'N/A'.tr();
    }
    final parts = description.split('-');
    if (parts.length < 2) {
      return description;
    }
    final valueStr = parts.sublist(1).join('-');
    final value = double.tryParse(valueStr);
    if (value == null) {
      return valueStr;
    }
    final formatter = NumberFormat('#,##0');
    return '${formatter.format(value)} SAR';
  }
  String _extractBenefitLabel(String? description) {
    if (description == null || description.isEmpty) {
      return '';
    }
    final parts = description.split('-');
    if (parts.isEmpty) {
      return description;
    }
    return parts[0].trim();
  }
  Widget _buildProductInformationCard(MedicalProvider medicalProvider) {
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    final isArabic = languageProvider.locale.languageCode == 'ar';
    final basicBenefits = medicalProvider.premiumDetails?.basicBenefits ?? [];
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
                Icon(Icons.info_outline, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'Product Information'.tr(),
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (basicBenefits.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'No product information available'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              )
            else
              ...basicBenefits.asMap().entries.map((entry) {
                final index = entry.key;
                final benefit = entry.value;
                final description =
                    isArabic &&
                            benefit.descAr != null &&
                            benefit.descAr!.isNotEmpty
                        ? benefit.descAr!
                        : (benefit.descEn ?? '');
                final label = _extractBenefitLabel(description);
                final value = _parseAndFormatBenefitValue(description);
                return Column(
                  children: [
                    if (index > 0) const Divider(height: 24),
                    _buildInfoRow(
                      label.isNotEmpty
                          ? label
                          : 'Benefit ${benefit.code ?? index + 1}',
                      value,
                    ),
                  ],
                );
              }),
          ],
        ),
      ),
    );
  }
  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: Colors.grey[700]),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
  Widget _buildPremiumDetailsCard(MedicalProvider medicalProvider) {
    final premium = medicalProvider.premiumDetails?.premiumDetails;
    final gross = premium?.gross ?? 0.0;
    final discountPer = premium?.discountPer ?? 0.0;
    final discount = premium?.discount ?? 0.0;
    final vat = premium?.vat ?? 0.0;
    final totalPremium = premium?.totalPremium ?? 0.0;
    if (medicalProvider.isLoadingPremium) {
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.account_balance_wallet, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Premium Details'.tr(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Loading premium details...',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }
    if (medicalProvider.error != null && premium == null) {
      return Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(Icons.account_balance_wallet, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Premium Details'.tr(),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Icon(Icons.error_outline, color: AppColors.error, size: 48),
              const SizedBox(height: 8),
              Text(
                'Failed to load premium details',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.error),
              ),
              const SizedBox(height: 4),
              Text(
                medicalProvider.error ?? 'Unknown error',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadPremiumDetails,
                icon: const Icon(Icons.refresh),
                label: Text('Retry'.tr()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }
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
                  'Premium Details'.tr(),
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
            if (premium == null && !medicalProvider.isLoadingPremium) ...[
              const SizedBox(height: 8),
              Text(
                '* Premium details not available. Please ensure members are verified and saved.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.warning,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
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
                    : isDiscount
                    ? AppColors.success
                    : null,
          ),
        ),
      ],
    );
  }
  Widget _buildActionButtonsSection(MedicalProvider medicalProvider) {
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
  ) {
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
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () {
                final route =
                    medicalProvider.hasHdfBeenFilled
                        ? '/medical-health-declaration'
                        : '/medical-member-details';
                context.go(route);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text('Back'.tr()),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: () => _handleNextButton(medicalProvider),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text('Next'.tr()),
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
  String _escapeCsvField(String? value) {
    if (value == null || value.isEmpty) return '';
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
  String _formatNumberForCsv(num? value) {
    if (value == null) return '';
    return value.toStringAsFixed(2);
  }
  String _generateMemberPricesCSV() {
    final memberPremium = medicalProvider.premiumDetails?.memberPremium ?? [];
    final memberList = medicalProvider.memberList;
    final memberMap = <int, Member>{};
    for (final member in memberList) {
      if (member.identityNo != null) {
        memberMap[member.identityNo!] = member;
      }
    }
    final processedIdentityNos = <int>{};
    final headers = [
      'Member Name',
      'Member Type',
      'Identity Number',
      'Sponsor Number',
      'Class Name',
      'Class Code',
      'Relation',
      'Relation Code',
      'Gender',
      'Gender Code',
      'Marital Status',
      'Marital Status Code',
      'Nationality',
      'Nationality Code',
      'Age',
      'Birth Date (Gregorian)',
      'Birth Date (Hijri)',
      'ID Expiry',
      'Mobile Number',
      'Gross',
      'VAT',
      'Premium',
      'Total',
      'Building No',
      'Street',
      'District',
      'City Code',
      'Zip Code',
      'Unit No',
      'Additional No',
      'Weight',
      'Height',
      'Occupation Code',
      'Is Verified',
      'Remarks',
    ];
    final csvRows = <String>[];
    csvRows.add(headers.map(_escapeCsvField).join(','));
    for (final premium in memberPremium) {
      final identityNoStr = premium.identityNo;
      int? identityNo;
      if (identityNoStr != null && identityNoStr.isNotEmpty) {
        identityNo = int.tryParse(identityNoStr);
      }
      Member? member;
      if (identityNo != null) {
        member = memberMap[identityNo];
        processedIdentityNos.add(identityNo);
      }
      final row = [
        _escapeCsvField(premium.memberName ?? member?.name ?? ''),
        _escapeCsvField(premium.memberType ?? member?.memberType ?? ''),
        _escapeCsvField(
          premium.identityNo ?? (member?.identityNo?.toString() ?? ''),
        ),
        _escapeCsvField(member?.sponsorNo?.toString() ?? ''),
        _escapeCsvField(premium.className ?? member?.className ?? ''),
        _escapeCsvField(member?.classCode?.toString() ?? ''),
        _escapeCsvField(member?.relation ?? ''),
        _escapeCsvField(member?.relationCode?.toString() ?? ''),
        _escapeCsvField(premium.gender ?? ''),
        _escapeCsvField(member?.genderCode?.toString() ?? ''),
        _escapeCsvField(premium.maritalStatus ?? member?.maritalStatus ?? ''),
        _escapeCsvField(member?.maritalStatusCode?.toString() ?? ''),
        _escapeCsvField(premium.nationality ?? ''),
        _escapeCsvField(member?.nationalityCode?.toString() ?? ''),
        _escapeCsvField(premium.age ?? ''),
        _escapeCsvField(member?.birthDateG ?? ''),
        _escapeCsvField(member?.birthDateH ?? ''),
        _escapeCsvField(member?.idExpiry ?? ''),
        _escapeCsvField(member?.mobileNo ?? ''),
        _formatNumberForCsv(premium.gross),
        _formatNumberForCsv(premium.vat),
        _formatNumberForCsv(premium.premium),
        _formatNumberForCsv(premium.total),
        _escapeCsvField(member?.buildingNo?.toString() ?? ''),
        _escapeCsvField(member?.street ?? ''),
        _escapeCsvField(member?.district ?? ''),
        _escapeCsvField(member?.cityCode?.toString() ?? ''),
        _escapeCsvField(member?.zipCode?.toString() ?? ''),
        _escapeCsvField(member?.unitNo?.toString() ?? ''),
        _escapeCsvField(member?.additionalNo?.toString() ?? ''),
        _escapeCsvField(
          (member != null && member.hdf != null && member.hdf!.isNotEmpty)
              ? (member.weight?.toString() ?? '')
              : '',
        ),
        _escapeCsvField(
          (member != null && member.hdf != null && member.hdf!.isNotEmpty)
              ? (member.height?.toString() ?? '')
              : '',
        ),
        _escapeCsvField(member?.occupationCode?.toString() ?? ''),
        _escapeCsvField(member?.isVerified?.toString() ?? ''),
        _escapeCsvField(member?.remarks ?? ''),
      ];
      csvRows.add(row.join(','));
    }
    for (final member in memberList) {
      if (member.identityNo != null &&
          !processedIdentityNos.contains(member.identityNo!)) {
        final row = [
          _escapeCsvField(member.name ?? ''),
          _escapeCsvField(member.memberType ?? ''),
          _escapeCsvField(member.identityNo?.toString() ?? ''),
          _escapeCsvField(member.sponsorNo?.toString() ?? ''),
          _escapeCsvField(member.className ?? ''),
          _escapeCsvField(member.classCode?.toString() ?? ''),
          _escapeCsvField(member.relation ?? ''),
          _escapeCsvField(member.relationCode?.toString() ?? ''),
          _escapeCsvField(''),
          _escapeCsvField(member.genderCode?.toString() ?? ''),
          _escapeCsvField(member.maritalStatus ?? ''),
          _escapeCsvField(member.maritalStatusCode?.toString() ?? ''),
          _escapeCsvField(''),
          _escapeCsvField(member.nationalityCode?.toString() ?? ''),
          _escapeCsvField(''),
          _escapeCsvField(member.birthDateG ?? ''),
          _escapeCsvField(member.birthDateH ?? ''),
          _escapeCsvField(member.idExpiry ?? ''),
          _escapeCsvField(member.mobileNo ?? ''),
          '',
          '',
          '',
          '',
          _escapeCsvField(member.buildingNo?.toString() ?? ''),
          _escapeCsvField(member.street ?? ''),
          _escapeCsvField(member.district ?? ''),
          _escapeCsvField(member.cityCode?.toString() ?? ''),
          _escapeCsvField(member.zipCode?.toString() ?? ''),
          _escapeCsvField(member.unitNo?.toString() ?? ''),
          _escapeCsvField(member.additionalNo?.toString() ?? ''),
          _escapeCsvField(
            (member.hdf != null && member.hdf!.isNotEmpty)
                ? (member.weight?.toString() ?? '')
                : '',
          ),
          _escapeCsvField(
            (member.hdf != null && member.hdf!.isNotEmpty)
                ? (member.height?.toString() ?? '')
                : '',
          ),
          _escapeCsvField(member.occupationCode?.toString() ?? ''),
          _escapeCsvField(member.isVerified?.toString() ?? ''),
          _escapeCsvField(member.remarks ?? ''),
        ];
        csvRows.add(row.join(','));
      }
    }
    return csvRows.join('\n');
  }
  Future<void> _downloadMemberPricesCSV(BuildContext context) async {
    try {
      final csvContent = _generateMemberPricesCSV();
      if (csvContent.isEmpty || csvContent.split('\n').length <= 1) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No member data available to download'.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
      final timestamp =
          DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
      final fileName = 'Member_Prices_$timestamp.csv';
      await download_helper.DownloadHelper.downloadFile(csvContent, fileName);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Member prices downloaded successfully'.tr()),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error downloading member prices: $e'.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    final memberPremium = medicalProvider.premiumDetails?.memberPremium ?? [];
    final memberList = medicalProvider.memberList;
    final memberMap = <int, Member>{};
    for (final member in memberList) {
      if (member.identityNo != null) {
        memberMap[member.identityNo!] = member;
      }
    }
    return Dialog(
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxHeight: 600),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Member Prices',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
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
                        itemCount: memberPremium.length,
                        itemBuilder: (context, index) {
                          final premium = memberPremium[index];
                          String? displayName = premium.memberName;
                          if ((displayName == null || displayName.isEmpty) &&
                              premium.identityNo != null) {
                            final identityNo = int.tryParse(
                              premium.identityNo!,
                            );
                            if (identityNo != null &&
                                memberMap.containsKey(identityNo)) {
                              displayName = memberMap[identityNo]?.name;
                            }
                          }
                          displayName = displayName ?? 'Member ${index + 1}';
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    displayName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildMemberDetailRow(
                                    context,
                                    'Member Type',
                                    premium.memberType ?? 'N/A',
                                  ),
                                  _buildMemberDetailRow(
                                    context,
                                    'Identity Number',
                                    premium.identityNo ?? 'N/A',
                                  ),
                                  _buildMemberDetailRow(
                                    context,
                                    'Class Name',
                                    premium.className ?? 'N/A',
                                  ),
                                  _buildMemberDetailRow(
                                    context,
                                    'Gross',
                                    premium.gross != null
                                        ? '${premium.gross!.toStringAsFixed(2)} SAR'
                                        : 'N/A',
                                  ),
                                  _buildMemberDetailRow(
                                    context,
                                    'VAT',
                                    premium.vat != null
                                        ? '${premium.vat!.toStringAsFixed(2)} SAR'
                                        : 'N/A',
                                  ),
                                  _buildMemberDetailRow(
                                    context,
                                    'Total',
                                    premium.total != null
                                        ? '${premium.total!.toStringAsFixed(2)} SAR'
                                        : 'N/A',
                                  ),
                                  _buildMemberDetailRow(
                                    context,
                                    'Gender',
                                    premium.gender ?? 'N/A',
                                  ),
                                  _buildMemberDetailRow(
                                    context,
                                    'Marital Status',
                                    premium.maritalStatus ?? 'N/A',
                                  ),
                                  _buildMemberDetailRow(
                                    context,
                                    'Nationality',
                                    premium.nationality ?? 'N/A',
                                  ),
                                  _buildMemberDetailRow(
                                    context,
                                    'Age'.tr(),
                                    premium.age ?? 'N/A',
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _downloadMemberPricesCSV(context),
                    icon: const Icon(Icons.download),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Download'.tr()),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('Close'.tr()),
                  ),
                ),
              ],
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
class _TermsAndConditionsDialog extends StatelessWidget {
  final VoidCallback onDownload;
  const _TermsAndConditionsDialog({required this.onDownload});
  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxHeight: 600),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Terms and Conditions',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Medical Insurance Terms and Conditions',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '1. Coverage Period: The insurance coverage will be effective from the policy start date as specified in your quotation.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '2. Premium Payment: Premium must be paid in full before the policy becomes active.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '3. Claims: All claims must be submitted within the specified time frame as per policy terms.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '4. Network Providers: Services must be obtained from network providers to be eligible for coverage.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '5. Exclusions: Pre-existing conditions and certain treatments may be excluded as per policy terms.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Please read the full policy document for complete terms and conditions.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onDownload,
                    icon: const Icon(Icons.download),
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Download'.tr()),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('Close'.tr()),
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