import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/medmal_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../models/medmal_premium_response.dart';

class MedmalCoverInfoScreen extends StatefulWidget {
  const MedmalCoverInfoScreen({super.key});

  @override
  State<MedmalCoverInfoScreen> createState() => _MedmalCoverInfoScreenState();
}

class _MedmalCoverInfoScreenState extends State<MedmalCoverInfoScreen> {
  final _promoCodeController = TextEditingController();
  bool _promoApplied = false;
  bool _hasFetchedPremium = false;

  @override
  void dispose() {
    _promoCodeController.dispose();
    super.dispose();
  }

  void _fetchPremium() async {
    if (_hasFetchedPremium) return;
    _hasFetchedPremium = true;
    
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    await medmalProvider.fetchMedmalPremium();
  }

  void _applyPromoCode() {
    if (_promoCodeController.text.trim().isNotEmpty) {
      setState(() {
        _promoApplied = true;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Promo code "${_promoCodeController.text.trim()}" applied successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _showPremiumBreakdown(BuildContext context) {
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    final premiumData = medmalProvider.premiumData;

    if (premiumData == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Premium data not available'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                margin: EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Header
              Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Detailed Premium Breakdown',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              
              Divider(height: 1),
              
              // Breakdown
              Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildBreakdownRow(
                      'Gross Premium',
                      premiumData.grossPremium ?? 0.0,
                    ),
                    if ((premiumData.ncdAmount ?? 0.0) > 0) ...[
                      SizedBox(height: 12),
                      _buildBreakdownRow(
                        'NCD Amount (${(premiumData.ncdPercentage ?? 0.0).toInt()}%)',
                        -(premiumData.ncdAmount ?? 0.0),
                      ),
                    ],
                    SizedBox(height: 12),
                    _buildBreakdownRow(
                      'Total Premium (Excluding VAT)',
                      premiumData.totalExcludingVat ?? 0.0,
                      isBold: true,
                    ),
                    SizedBox(height: 12),
                    _buildBreakdownRow(
                      'Value Added Tax (${(premiumData.vatPercentage ?? 15.0).toInt()}%)',
                      premiumData.vatAmount ?? 0.0,
                    ),
                    SizedBox(height: 12),
                    _buildBreakdownRow(
                      'Total Premium (Including VAT)',
                      premiumData.totalIncludingVat ?? 0.0,
                      isBold: true,
                      isTotal: true,
                    ),
                  ],
                ),
              ),
              
              SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBreakdownRow(String label, double amount, {bool isBold = false, bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            color: isTotal ? Colors.red : AppColors.textPrimary,
          ),
        ),
        Text(
          'SAR ${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
            color: isTotal ? Colors.red : AppColors.textPrimary,
          ),
        ),
      ],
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
              title: const Text('Cover & Premium Information'),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => NavigationHelper.safePop(
                  context,
                  fallbackRoute: '/medmal',
                ),
              ),
            ),
            body: SafeArea(
              bottom: true,
              child: Consumer<MedmalProvider>(
                builder: (context, medmalProvider, child) {
                  final premiumData = medmalProvider.premiumData;

                  return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Cover Information Section
                      _buildCoverInfoSection(context, medmalProvider),
                      
                      const SizedBox(height: 24),

                      // Premium Information Section
                      _buildPremiumInfoSection(context, premiumData),

                      const SizedBox(height: 24),

                      // Add Additional Covers Button
                      _buildAddAdditionalCoversButton(context, medmalProvider),

                      const SizedBox(height: 24),

                      // Promo Code Section
                      _buildPromoCodeSection(context),

                      const SizedBox(height: 32),

                      // Navigation Buttons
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

  Widget _buildCoverInfoSection(BuildContext context, MedmalProvider medmalProvider) {
    final premiumData = medmalProvider.premiumData;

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
            'Cover Information',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          // Covers Table
          if (premiumData?.mandatoryCovers != null && premiumData!.mandatoryCovers!.isNotEmpty) ...[
            ...premiumData.mandatoryCovers!.asMap().entries.map((entry) {
              final index = entry.key;
              final cover = entry.value;
              return _buildCoverRow(
                context,
                index + 1,
                cover['CoverDescription']?.toString() ?? '',
                cover['Price']?.toDouble() ?? 0.0,
                cover['SumInsured']?.toDouble(),
              );
            }),
          ] else ...[
            Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'No cover information available',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCoverRow(BuildContext context, int serialNum, String description, double premium, double? sumInsured) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Serial: $serialNum',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                Text(
                  'SAR ${premium.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(fontSize: 14),
            ),
            if (sumInsured != null) ...[
              const SizedBox(height: 4),
              Text(
                'Sum Insured: SAR ${sumInsured.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumInfoSection(BuildContext context, MedmalPremiumData? premiumData) {
    if (premiumData == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
      );
    }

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
          Text(
            'Premium Information in SAR',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          // Premium Details
          _buildPremiumRow(
            'Total Premium (Excluding VAT)',
            premiumData.totalExcludingVat ?? 0.0,
            false,
          ),
          const Divider(height: 24),
          _buildPremiumRow(
            'Value Added Tax',
            '${premiumData.vatAmount?.toStringAsFixed(2)} (${(premiumData.vatPercentage ?? 15.0).toInt()}%)',
            false,
            isText: false,
          ),
          const Divider(height: 24),
          _buildPremiumRow(
            'Total Premium Including VAT',
            premiumData.totalIncludingVat ?? 0.0,
            true,
            isText: false,
          ),
          const SizedBox(height: 20),
          
          // Premium Breakdown Link
          Align(
            alignment: RtlHelper.getAlignment(context),
            child: GestureDetector(
              onTap: () => _showPremiumBreakdown(context),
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
    );
  }

  Widget _buildPremiumRow(String label, dynamic value, bool isTotal, {bool isText = true}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.w500,
              color: isTotal ? Colors.red : AppColors.textPrimary,
            ),
          ),
        ),
        Text(
          isText ? 'SAR ${(value as double).toStringAsFixed(2)}' : value.toString(),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: isTotal ? Colors.red : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildPromoCodeSection(BuildContext context) {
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
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _promoCodeController,
                  decoration: InputDecoration(
                    hintText: 'Enter promo code',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _applyPromoCode,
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
                child: const Text('Apply'),
              ),
            ],
          ),
          if (_promoApplied) ...[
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
                  Text(
                    'Promo code applied successfully!',
                    style: TextStyle(
                      color: AppColors.success,
                      fontWeight: FontWeight.w500,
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

  Widget _buildAddAdditionalCoversButton(BuildContext context, MedmalProvider medmalProvider) {
    final premiumData = medmalProvider.premiumData;
    final hasAdditionalCovers = premiumData?.additionalCovers != null && 
                                 premiumData!.additionalCovers!.isNotEmpty;
    final selectedCount = medmalProvider.selectedAdditionalCovers.length;

    if (!hasAdditionalCovers) {
      return const SizedBox.shrink();
    }

    return Container(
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
            Text(selectedCount > 0 
              ? 'Add Additional Covers ($selectedCount selected)' 
              : 'Add Additional Covers'),
          ],
        ),
      ),
    );
  }

  void _showAdditionalCoversSheet(BuildContext context, MedmalProvider medmalProvider) {
    final premiumData = medmalProvider.premiumData;
    final additionalCovers = premiumData?.additionalCovers ?? [];

    if (additionalCovers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No additional covers available'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final isArabic = languageProvider.language == 'ar';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                margin: EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              // Header
              Padding(
                padding: EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Additional Covers',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (medmalProvider.selectedAdditionalCovers.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          medmalProvider.setSelectedAdditionalCovers([]);
                        },
                        child: Text('Clear All'),
                      ),
                  ],
                ),
              ),
              
              Divider(height: 1),
              
              // Additional Covers List
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.all(20),
                  itemCount: additionalCovers.length,
                  itemBuilder: (context, index) {
                    final cover = additionalCovers[index];
                    final isSelected = medmalProvider.isAdditionalCoverSelected(cover);
                    final description = isArabic 
                      ? (cover['CoverDescription_Ar']?.toString() ?? cover['CoverDescription']?.toString() ?? '')
                      : (cover['CoverDescription']?.toString() ?? '');
                    final price = cover['Price']?.toDouble() ?? 0.0;
                    final vatAmount = cover['Vat_Amount']?.toDouble() ?? 0.0;
                    final sumInsured = cover['SumInsured']?.toDouble();

                    return Card(
                      margin: EdgeInsets.only(bottom: 12),
                      child: CheckboxListTile(
                        title: Text(
                          description,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (sumInsured != null) ...[
                              SizedBox(height: 4),
                              Text(
                                'Sum Insured: SAR ${sumInsured.toStringAsFixed(2)}',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                            SizedBox(height: 4),
                            Text(
                              'Price: SAR ${price.toStringAsFixed(2)}',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                            ),
                            if (vatAmount > 0) ...[
                              SizedBox(height: 2),
                              Text(
                                'VAT: SAR ${vatAmount.toStringAsFixed(2)}',
                                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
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
              
              // Footer with total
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
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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
                          child: Text('Done'),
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
                      child: Text('Close'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  double _calculateSelectedCoversTotal(List<Map<String, dynamic>> selectedCovers) {
    double total = 0.0;
    for (var cover in selectedCovers) {
      final price = cover['Price']?.toDouble() ?? 0.0;
      final vatAmount = cover['Vat_Amount']?.toDouble() ?? 0.0;
      total += price + vatAmount;
    }
    return total;
  }

  Widget _buildNavigationButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => NavigationHelper.safePop(
              context,
              fallbackRoute: '/medmal',
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Previous'),
          ),
        ),
        const SizedBox(width: 16),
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
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Next'),
          ),
        ),
      ],
    );
  }
}

