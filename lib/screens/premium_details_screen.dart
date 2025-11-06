import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/motor_premium_provider.dart';
import '../config/theme.dart';

class PremiumDetailsScreen extends StatelessWidget {
  const PremiumDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final premiumProvider = Provider.of<MotorPremiumProvider>(context);
    final premiumData = premiumProvider.premiumData;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Premium Details'),
        elevation: 0,
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // TPL Premium Card
            _buildPremiumCard(context, premiumData),
            const SizedBox(height: 16),
            // Promo Code Section
            _buildPromoCodeSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumCard(BuildContext context, premiumData) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'TPL Premium',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 20),

            // Premium Breakdown
            _buildPremiumRow(
              'Third Party Civil Liability Insurance',
              premiumData?.thirdPartyLiability?.toStringAsFixed(2) ?? '0.00',
            ),
            const Divider(),
            _buildPremiumRow(
              'Gross Premium',
              premiumData?.grossPremium?.toStringAsFixed(2) ?? '0.00',
            ),
            const Divider(),
            _buildPremiumRow(
              'NCD',
              '${premiumData?.ncdAmount?.toStringAsFixed(2) ?? '0.00'} (${premiumData?.ncdPercentage?.toStringAsFixed(0) ?? '0'}%)',
            ),
            const Divider(),
            _buildPremiumRow(
              'Total (Excluding VAT)',
              premiumData?.totalExcludingVat?.toStringAsFixed(2) ?? '0.00',
            ),
            const Divider(),
            _buildPremiumRow(
              'VAT',
              '${premiumData?.vatAmount?.toStringAsFixed(2) ?? '0.00'} (${premiumData?.vatPercentage?.toStringAsFixed(0) ?? '15'}%)',
            ),
            const Divider(thickness: 2),
            _buildPremiumRow(
              'Total (Including VAT)',
              premiumData?.totalIncludingVat?.toStringAsFixed(2) ?? '0.00',
              isTotal: true,
            ),

            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Add more covers functionality - enabled
                      // Check if additional covers are available from premium data
                      final hasAdditionalCovers = premiumData?.additionalCovers != null && 
                                                 premiumData!.additionalCovers!.isNotEmpty;
                      if (hasAdditionalCovers) {
                        // TODO: Navigate to additional covers selection screen
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Additional covers selection available'),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('No additional covers available'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add More Covers'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Navigate to payment screen
                      context.push('/payment');
                    },
                    icon: const Icon(Icons.shopping_cart),
                    label: const Text('Purchase'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumRow(String label, String amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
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
          Text(
            amount,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
              color: isTotal ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoCodeSection(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Do you have promo code?',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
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
              onPressed: () {
                // Apply promo code - to be implemented
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Promo code applied')),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }
}
