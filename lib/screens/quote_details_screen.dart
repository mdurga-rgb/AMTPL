import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/quotes_provider.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/theme_provider.dart';
import '../config/theme.dart';
import 'widgets/language_toggle_button.dart';
import 'package:easy_localization/easy_localization.dart';
class QuoteDetailsScreen extends StatelessWidget {
  final String quotationNumber;
  const QuoteDetailsScreen({super.key, required this.quotationNumber});
  @override
  Widget build(BuildContext context) {
    return Consumer3<QuotesProvider, LanguageProvider, ThemeProvider>(
      builder: (
        context,
        quotesProvider,
        languageProvider,
        themeProvider,
        child,
      ) {
        final quote = quotesProvider.getQuoteByNumber(quotationNumber);
        if (quote == null) {
          return Directionality(
            textDirection: languageProvider.textDirection,
            child: Scaffold(
              appBar: AppBar(
                title: Text('Quotation Details'.tr()),
                actions: const [LanguageToggleButton()],
              ),
              body: Center(
                child: Text('Quotation not found'.tr()),
              ),
            ),
          );
        }
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
              title: Text('Quotation Details'.tr()),
              actions: const [LanguageToggleButton()],
            ),
            body: SafeArea(
              bottom: true,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildQuoteHeader(context, quote),
                    const SizedBox(height: 24),
                    _buildQuoteInfo(context, quote),
                    if (quote.premiumData != null) ...[
                      const SizedBox(height: 24),
                      _buildPremiumDetails(context, quote),
                    ],
                    if (quote.status != 'cancelled'.tr()) ...[
                      const SizedBox(height: 24),
                      _buildCancelButton(context, quote, quotesProvider),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  Widget _buildQuoteHeader(BuildContext context, Quote quote) {
    final isCancelled = quote.status == 'cancelled'.tr();
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quotation Number'.tr(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        quote.quotationNumber,
                        style: Theme.of(
                          context,
                        ).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color:
                        isCancelled
                            ? AppColors.statusCancelled.withOpacity(0.1)
                            : AppColors.statusActive.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isCancelled
                        ? 'Cancelled'.tr()
                        : 'Active'.tr(),
                    style: TextStyle(
                      color:
                          isCancelled
                              ? AppColors.statusCancelled
                              : AppColors.statusActive,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${'Created'.tr()}: ${_formatDate(quote.createdAt)}',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildQuoteInfo(BuildContext context, Quote quote) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Vehicle Information'.tr(),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (quote.regNo != null)
              _buildInfoRow(
                context,
                'Registration Number'.tr(),
                quote.regNo!,
              ),
            if (quote.vehicleMake != null)
              _buildInfoRow(
                context,
                'Make'.tr(),
                quote.vehicleMake!,
              ),
            if (quote.vehicleModel != null)
              _buildInfoRow(
                context,
                'Model'.tr(),
                quote.vehicleModel!,
              ),
          ],
        ),
      ),
    );
  }
  Widget _buildPremiumDetails(BuildContext context, Quote quote) {
    final premium = quote.premiumData;
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Premium'.tr(),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (premium?.totalExcludingVat != null)
              _buildInfoRow(
                context,
                'Premium'.tr(),
                '${premium!.totalExcludingVat} SAR',
              ),
          ],
        ),
      ),
    );
  }
  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildCancelButton(
    BuildContext context,
    Quote quote,
    QuotesProvider quotesProvider,
  ) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _showCancelDialog(context, quote, quotesProvider),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.error,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text('Cancel Quotation'.tr()),
      ),
    );
  }
  void _showCancelDialog(
    BuildContext context,
    Quote quote,
    QuotesProvider quotesProvider,
  ) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text('Cancel Quotation'.tr()),
            content: Text('Are you sure you want to cancel this quotation?'.tr()),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('Back'.tr()),
              ),
              TextButton(
                onPressed: () {
                  quotesProvider.cancelQuote(quote.quotationNumber);
                  Navigator.of(context).pop();
                  context.pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Quotation cancelled successfully'.tr(),
                      ),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                child: Text(
                  'Cancel'.tr(),
                  style: const TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ),
    );
  }
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}