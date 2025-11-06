import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/travel_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../models/travel_premium_response.dart';
import '../models/travel_cover_selection.dart';

class TravelPaymentScreen extends StatefulWidget {
  const TravelPaymentScreen({super.key});

  @override
  State<TravelPaymentScreen> createState() => _TravelPaymentScreenState();
}

class _TravelPaymentScreenState extends State<TravelPaymentScreen> {
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, TravelProvider>(
      builder: (context, languageProvider, travelProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              title: const Text('Payment'),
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
                  fallbackRoute: '/travel-review',
                ),
              ),
            ),
            body: SafeArea(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment:
                              RtlHelper.getCrossAxisAlignment(context),
                          children: [
                            // Information Display
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.payment,
                                    size: 64,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Payment Information',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(height: 24),
                                  _buildInfoRow(
                                    'Quotation Number',
                                    travelProvider.quotationNumber ?? 'N/A',
                                  ),
                                  if (travelProvider.insuredInfo?.insuredInfo !=
                                      null)
                                    _buildInfoRow(
                                      'Name',
                                      travelProvider.insuredInfo!.insuredInfo!
                                              .nameEng ??
                                          'N/A',
                                    ),
                                  if (travelProvider.premiumData != null)
                                    _buildInfoRow(
                                      'Premium',
                                      'SAR ${_calculateTotalPremium(travelProvider.premiumData, travelProvider)?.toStringAsFixed(2) ?? "0.00"}',
                                      isPrimary: true,
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Payment Type Selection
                            DropdownButtonFormField<String>(
                              decoration: InputDecoration(
                                labelText: 'Payment Type',
                                hintText: 'Select payment type',
                                prefixIcon: const Icon(Icons.payment),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              value: travelProvider.selectedPaymentType,
                              items: ['Credit Card', 'Debit Card', 'Bank Transfer']
                                  .map((type) {
                                return DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                );
                              }).toList(),
                              onChanged: travelProvider.setSelectedPaymentType,
                            ),
                            const SizedBox(height: 24),

                            // Terms Checkbox
                            CheckboxListTile(
                              title: const Text(
                                'I agree to policy terms and conditions',
                              ),
                              value: travelProvider.policyTermsAgreed,
                              onChanged: (value) => travelProvider.setPolicyTermsAgreed(value ?? false),
                              controlAffinity:
                                  ListTileControlAffinity.leading,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Proceed to Pay Button
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border(top: BorderSide(color: AppColors.border)),
                      ),
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: travelProvider.selectedPaymentType !=
                                          null &&
                                      travelProvider.policyTermsAgreed
                                  ? () {
                                      _proceedToPayment(context, travelProvider);
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              child: const Text('Proceed to Pay'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => NavigationHelper.safePop(
                                context,
                                fallbackRoute: '/travel-review',
                              ),
                              child: const Text('Back'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isPrimary = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isPrimary ? null : AppColors.textSecondary,
              fontSize: isPrimary ? 18 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: isPrimary ? 18 : 14,
              color: isPrimary ? AppColors.primary : null,
            ),
          ),
        ],
      ),
    );
  }

  double? _calculateTotalPremium(TravelPremiumResponse? premiumData, TravelProvider travelProvider) {
    if (premiumData == null) return null;
    
    double total = 0.0;
    
    // Sum mandatory covers
    if (premiumData.mandatoryCoversInfo != null) {
      for (var cover in premiumData.mandatoryCoversInfo!) {
        final price = cover['Price']?.toDouble();
        if (price != null) {
          total += price;
        }
      }
    }
    
    // Sum selected additional covers
    if (premiumData.additionalCoversInfo != null) {
      for (var cover in premiumData.additionalCoversInfo!) {
        final coverCode = cover['CoverCode']?.toString() ?? '';
        final coverSelection = travelProvider.coverSelections
            .firstWhere(
              (c) => c.coverCode == coverCode,
              orElse: () => TravelCoverSelection(coverCode: coverCode, coverName: ''),
            );
        if (coverSelection.isSelected) {
          final price = cover['Price']?.toDouble();
          if (price != null) {
            total += price;
          }
        }
      }
    }
    
    return total;
  }

  void _proceedToPayment(
    BuildContext context,
    TravelProvider travelProvider,
  ) {
    // TODO: Implement payment flow
    // This would typically navigate to a payment gateway or process payment
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Payment Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              color: AppColors.success,
              size: 64,
            ),
            const SizedBox(height: 16),
            const Text('Payment request submitted successfully'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.go('/dashboard');
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}


