import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/travel_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../core/services/travel_service.dart';
import '../models/travel_premium_request.dart';
import '../models/travel_member.dart';
import '../models/travel_ddl_response.dart';
import '../models/travel_cover_selection.dart';

class TravelPremiumScreen extends StatefulWidget {
  const TravelPremiumScreen({super.key});

  @override
  State<TravelPremiumScreen> createState() => _TravelPremiumScreenState();
}

class _TravelPremiumScreenState extends State<TravelPremiumScreen> {
  final _promoCodeController = TextEditingController();
  bool _isLoadingPremium = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchPremium();
    });
  }

  @override
  void dispose() {
    _promoCodeController.dispose();
    super.dispose();
  }

  Future<void> _fetchPremium() async {
    setState(() {
      _isLoadingPremium = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final travelProvider = Provider.of<TravelProvider>(context, listen: false);

      if (!travelProvider.isTravelFormValid ||
          travelProvider.selectedPlanCodes.isEmpty ||
          travelProvider.insuredInfo == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please complete previous steps'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      // Auto-detect zone if not already set
      final zoneCode = travelProvider.autoDetectedZoneCode ??
          travelProvider.detectZoneFromCountries();

      // Get first selected plan code (or handle multiple plans)
      final planCode = travelProvider.selectedPlanCodes.first;
      final plan = travelProvider.travelPlanTypeList
          .firstWhere((p) => p.planCode == planCode);

      // Convert members to dependents format
      final dependents = travelProvider.members
          .map((member) => {
                'DependentId': null,
                'DependentBirthDate': member.dateOfBirth,
                'DependentBirthDateG': member.dateOfBirthG,
                'DependentPassportExpDateG': member.passportExpDate,
                'DependentGenderCode': member.genderCode?.toString(),
                'DependentNationalityCode': member.nationalityCode?.toString(),
                'DependentFirstNameEn': member.name?.split(' ').first,
                'DependentMiddleNameEn': (member.name?.split(' ').length ?? 0) > 2
                    ? member.name!.split(' ')[1]
                    : '',
                'DependentLastNameEn': member.name?.split(' ').last,
                'DependentPassportNo': member.passportNumber,
                'DependentRelationCode': member.relationCode,
              })
          .toList();

      final request = TravelPremiumRequest(
        userId: authProvider.regNo ?? '',
        countryFrom: int.parse(travelProvider.selectedCountryFromCode!),
        countryTo: int.parse(travelProvider.selectedCountryToCode!),
        travelFrom: travelProvider.travelFromDate!.toIso8601String().split('T')[0],
        travelTo: travelProvider.travelToDate!.toIso8601String().split('T')[0],
        insuredDob: travelProvider.insuredInfo!.insuredInfo!.birthDateG ?? '',
        period: int.tryParse(plan.planCode) ?? 365,
        proposalNo: travelProvider.insuredInfo!.insuredInfo!.proposalNo ?? 0,
        promoCode: travelProvider.promoCode,
        dependents: dependents.isNotEmpty ? dependents.map((d) {
          return TravelDependent(
            dependentBirthDate: d['DependentBirthDate'] as String?,
            dependentBirthDateG: d['DependentBirthDateG'] as String?,
            dependentPassportExpDateG: d['DependentPassportExpDateG'] as String?,
            dependentGenderCode: d['DependentGenderCode'] as String?,
            dependentNationalityCode: d['DependentNationalityCode'] as String?,
            dependentFirstNameEn: d['DependentFirstNameEn'] as String?,
            dependentMiddleNameEn: d['DependentMiddleNameEn'] as String?,
            dependentLastNameEn: d['DependentLastNameEn'] as String?,
            dependentPassportNo: d['DependentPassportNo'] as String?,
            dependentRelationCode: d['DependentRelationCode'] as int?,
          );
        }).toList() : null,
      );

      final response = await TravelService.getTravelPremium(request: request);
      if (response.success && response.data != null) {
        travelProvider.setPremiumData(response.data);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message ?? 'Failed to fetch premium'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingPremium = false;
        });
      }
    }
  }

  void _applyPromoCode() {
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    travelProvider.setPromoCode(_promoCodeController.text.trim());
    _fetchPremium();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, TravelProvider>(
      builder: (context, languageProvider, themeProvider, travelProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              title: const Text('Premium Information'),
              leading: IconButton(
                icon: Icon(
                  RtlHelper.getRtlIcon(
                    context,
                    Icons.arrow_back_ios,
                    Icons.arrow_forward_ios,
                  ),
                ),
                onPressed: () => NavigationHelper.safePop(
                  context,
                  fallbackRoute: '/travel-plan-selection',
                ),
              ),
            ),
            body: _isLoadingPremium
                ? const Center(child: CircularProgressIndicator())
                : SafeArea(
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              crossAxisAlignment:
                                  RtlHelper.getCrossAxisAlignment(context),
                              children: [
                                // Header
                                _buildHeader(themeProvider),

                                const SizedBox(height: 32),

                                // Premium Information
                                if (travelProvider.premiumData != null) ...[
                                  _buildPremiumInfo(travelProvider),
                                  const SizedBox(height: 24),
                                ] else ...[
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.info_outline,
                                          size: 48,
                                          color: AppColors.textSecondary,
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          'Premium information will be displayed here',
                                          style: Theme.of(context).textTheme.bodyLarge,
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 8),
                                        TextButton(
                                          onPressed: () => _fetchPremium(),
                                          child: const Text('Fetch Premium'),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                ],

                                // Covers Information
                                if (travelProvider.premiumData != null)
                                  _buildCoversInfo(travelProvider),
                                const SizedBox(height: 24),

                                // Promo Code
                                _buildPromoCodeSection(),
                              ],
                            ),
                          ),
                        ),
                        // Navigation Buttons
                        _buildNavigationButtons(context, travelProvider),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(ThemeProvider themeProvider) {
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
            Icons.flight,
            size: 48,
            color: themeProvider.primaryColor,
          ),
          const SizedBox(height: 12),
          Text(
            'Travel Insurance',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: themeProvider.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Consumer<TravelProvider>(
            builder: (context, travelProvider, child) {
              final zoneCode = travelProvider.autoDetectedZoneCode;
              final zone = travelProvider.zoneList
                  .firstWhere(
                    (z) => z.code == zoneCode,
                    orElse: () => travelProvider.zoneList.isNotEmpty
                        ? travelProvider.zoneList.first
                        : TravelZoneItem(code: '', descEn: '', descAr: ''),
                  );
              return Text(
                zone.descEn ?? 'Premium Information',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                textAlign: TextAlign.center,
              );
            },
          ),
        ],
      ),
    );
  }

  double _calculateTotalPremium(TravelProvider travelProvider) {
    double total = 0.0;
    final premium = travelProvider.premiumData;
    
    if (premium == null) return 0.0;

    // Sum mandatory covers
    if (premium.mandatoryCoversInfo != null) {
      for (var cover in premium.mandatoryCoversInfo!) {
        final price = cover['Price']?.toDouble() ?? 0.0;
        total += price;
      }
    }

    // Sum selected additional covers
    if (premium.additionalCoversInfo != null) {
      for (var cover in premium.additionalCoversInfo!) {
        final coverCode = cover['CoverCode']?.toString() ?? '';
        final coverSelection = travelProvider.coverSelections
            .firstWhere(
              (c) => c.coverCode == coverCode,
              orElse: () => TravelCoverSelection(coverCode: coverCode, coverName: ''),
            );
        if (coverSelection.isSelected) {
          final price = cover['Price']?.toDouble() ?? 0.0;
          total += price;
        }
      }
    }

    return total;
  }

  double _calculateVAT(TravelProvider travelProvider) {
    double totalVAT = 0.0;
    final premium = travelProvider.premiumData;
    
    if (premium == null) return 0.0;

    // Sum VAT from mandatory covers
    if (premium.mandatoryCoversInfo != null) {
      for (var cover in premium.mandatoryCoversInfo!) {
        final vat = cover['Vat_Amount']?.toDouble() ?? 0.0;
        totalVAT += vat;
      }
    }

    // Sum VAT from selected additional covers
    if (premium.additionalCoversInfo != null) {
      for (var cover in premium.additionalCoversInfo!) {
        final coverCode = cover['CoverCode']?.toString() ?? '';
        final coverSelection = travelProvider.coverSelections
            .firstWhere(
              (c) => c.coverCode == coverCode,
              orElse: () => TravelCoverSelection(coverCode: coverCode, coverName: ''),
            );
        if (coverSelection.isSelected) {
          final vat = cover['Vat_Amount']?.toDouble() ?? 0.0;
          totalVAT += vat;
        }
      }
    }

    return totalVAT;
  }

  Widget _buildPremiumInfo(TravelProvider travelProvider) {
    final premium = travelProvider.premiumData!;
    final fromDate = travelProvider.travelFromDate;
    final toDate = travelProvider.travelToDate;
    final travelDays = fromDate != null && toDate != null
        ? toDate.difference(fromDate).inDays + 1
        : 0;

    final totalPremium = _calculateTotalPremium(travelProvider);
    final totalVAT = _calculateVAT(travelProvider);
    final totalIncludingVAT = totalPremium + totalVAT;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Premium Information',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Icon(
                Icons.account_balance_wallet,
                color: AppColors.primary,
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Travel Details
          _buildInfoRow(
            'Policy Effective Date',
            fromDate != null
                ? '${fromDate.day}/${fromDate.month}/${fromDate.year}'
                : 'N/A',
          ),
          _buildInfoRow(
            'Policy Expiry Date',
            toDate != null
                ? '${toDate.day}/${toDate.month}/${toDate.year}'
                : 'N/A',
          ),
          _buildInfoRow('Travel Days', '$travelDays days'),
          
          const Divider(height: 24),
          
          // Premium Breakdown
          Text(
            'Premium Breakdown',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          
          // Subtotal (Excluding VAT)
          _buildInfoRow(
            'Subtotal (Excluding VAT)',
            'SAR ${totalPremium.toStringAsFixed(2)}',
          ),
          
          // VAT
          if (totalVAT > 0) ...[
            _buildInfoRow(
              'VAT (15%)',
              'SAR ${totalVAT.toStringAsFixed(2)}',
            ),
          ],
          
          const Divider(height: 24, thickness: 2),
          
          // Grand Total
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Premium',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                'SAR ${totalIncludingVAT.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildCoversInfo(TravelProvider travelProvider) {
    final premium = travelProvider.premiumData!;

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
            'Covers Information',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),

          // Mandatory Covers
          if (premium.mandatoryCoversInfo != null &&
              premium.mandatoryCoversInfo!.isNotEmpty) ...[
            Text(
              'Mandatory Covers',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            ...premium.mandatoryCoversInfo!.map((cover) => _buildCoverItem(
                  cover,
                  travelProvider,
                  isOptional: false,
                )),
            const SizedBox(height: 16),
          ],

          // Additional/Optional Covers
          if (premium.additionalCoversInfo != null &&
              premium.additionalCoversInfo!.isNotEmpty) ...[
            Text(
              'Additional Covers',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 12),
            ...premium.additionalCoversInfo!.map((cover) => _buildCoverItem(
                  cover,
                  travelProvider,
                  isOptional: true,
                )),
          ],
        ],
      ),
    );
  }

  Widget _buildCoverItem(
    Map<String, dynamic> cover,
    TravelProvider travelProvider, {
    required bool isOptional,
  }) {
    final coverCode = cover['CoverCode']?.toString() ?? '';
    final coverName =
        cover['CoverName']?.toString() ?? cover['Name']?.toString() ?? '';
    final description =
        cover['CoverDescription']?.toString() ?? cover['Description']?.toString() ?? '';
    final price = cover['Price']?.toDouble() ?? 0.0;

    final coverSelection = travelProvider.coverSelections
        .firstWhere((c) => c.coverCode == coverCode,
            orElse: () => TravelCoverSelection(
                  coverCode: coverCode,
                  coverName: coverName,
                ));

    final vatAmount = cover['Vat_Amount']?.toDouble() ?? 0.0;
    final totalWithVAT = price + vatAmount;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          CheckboxListTile(
            title: Text(
              coverName,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: description.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(description),
                  )
                : null,
            value: isOptional ? coverSelection.isSelected : true,
            onChanged: isOptional
                ? (value) {
                    travelProvider.toggleCoverSelection(coverCode);
                    if (value == true) {
                      _showMemberSelectionDialog(coverCode, coverName, travelProvider);
                    }
                  }
                : null,
            secondary: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'SAR ${totalWithVAT.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                    fontSize: 16,
                  ),
                ),
                if (vatAmount > 0)
                  Text(
                    'incl. VAT',
                    style: TextStyle(
                      fontSize: 10,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
            controlAffinity: ListTileControlAffinity.leading,
          ),
          // Show selected members if cover is selected
          if (isOptional &&
              coverSelection.isSelected &&
              coverSelection.selectedMemberIds.isNotEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.05),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(12),
                  bottomRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.people, size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Selected for: ${coverSelection.selectedMemberIds.join(", ")}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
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

  void _showMemberSelectionDialog(
    String coverCode,
    String coverName,
    TravelProvider travelProvider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Members for $coverName'),
        content: StatefulBuilder(
          builder: (context, setState) {
            final selectedIds = List<String>.from(
              travelProvider.coverSelections
                  .firstWhere(
                    (c) => c.coverCode == coverCode,
                    orElse: () => TravelCoverSelection(
                      coverCode: coverCode,
                      coverName: coverName,
                    ),
                  )
                  .selectedMemberIds,
            );

            return SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'For which members should this cover be included?',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  ...travelProvider.members.asMap().entries.map((entry) {
                    final member = entry.value;
                    final memberId = member.iqamaNumber ?? 'Member ${entry.key}';
                    final isSelected = selectedIds.contains(memberId);
                    return CheckboxListTile(
                      title: Text(member.name ?? 'Member ${entry.key}'),
                      value: isSelected,
                      onChanged: (value) {
                        setState(() {
                          if (value == true) {
                            selectedIds.add(memberId);
                          } else {
                            selectedIds.remove(memberId);
                          }
                        });
                      },
                    );
                  }),
                ],
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final selectedIds = travelProvider.coverSelections
                  .firstWhere(
                    (c) => c.coverCode == coverCode,
                    orElse: () => TravelCoverSelection(
                      coverCode: coverCode,
                      coverName: coverName,
                    ),
                  )
                  .selectedMemberIds;
              travelProvider.updateCoverMemberSelection(coverCode, selectedIds);
              Navigator.of(context).pop();
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoCodeSection() {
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
            'Promo Code',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _promoCodeController,
                  decoration: InputDecoration(
                    hintText: 'Enter promo code',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _applyPromoCode,
                child: const Text('Apply'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons(
    BuildContext context,
    TravelProvider travelProvider,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => NavigationHelper.safePop(
                context,
                fallbackRoute: '/travel-plan-selection',
              ),
              child: const Text('Back'),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                // If member details were already entered before premium calculation, skip insured info page
                // and go directly to review
                if (travelProvider.members.isNotEmpty && travelProvider.insuredInfo != null) {
                  context.go('/travel-review');
                } else {
                  context.go('/travel-insured-info');
                }
              },
              child: const Text('Next'),
            ),
          ),
        ],
      ),
    );
  }
}
