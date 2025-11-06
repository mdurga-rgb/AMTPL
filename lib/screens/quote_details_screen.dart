import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
import '../core/providers/quotes_provider.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/theme_provider.dart';
import '../config/theme.dart';
import '../core/utils/rtl_helper.dart';
import 'widgets/language_toggle_button.dart';

class QuoteDetailsScreen extends StatelessWidget {
  final String quotationNumber;

  const QuoteDetailsScreen({
    super.key,
    required this.quotationNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer3<QuotesProvider, LanguageProvider, ThemeProvider>(
      builder: (context, quotesProvider, languageProvider, themeProvider, child) {
        final quote = quotesProvider.getQuoteByNumber(quotationNumber);

        if (quote == null) {
          return Directionality(
            textDirection: languageProvider.textDirection,
            child: Scaffold(
              appBar: AppBar(
                title: Text(AppLocalizations.of(context)!.quotationDetails),
                actions: const [LanguageToggleButton()],
              ),
              body: Center(
                child: Text(AppLocalizations.of(context)!.quoteNotFound),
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
              title: Text(AppLocalizations.of(context)!.quotationDetails),
              actions: const [LanguageToggleButton()],
            ),
            body: SingleChildScrollView(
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
                  if (quote.status != 'cancelled') ...[
                    const SizedBox(height: 24),
                    _buildCancelButton(context, quote, quotesProvider),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuoteHeader(BuildContext context, Quote quote) {
    final isCancelled = quote.status == 'cancelled';
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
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
                        AppLocalizations.of(context)!.quotationNumber,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        quote.quotationNumber,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isCancelled
                        ? AppColors.statusCancelled.withOpacity(0.1)
                        : AppColors.statusActive.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isCancelled
                        ? AppLocalizations.of(context)!.cancelled
                        : AppLocalizations.of(context)!.active,
                    style: TextStyle(
                      color: isCancelled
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
              '${AppLocalizations.of(context)!.created}: ${_formatDate(quote.createdAt)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuoteInfo(BuildContext context, Quote quote) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.vehicleInfo,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            if (quote.regNo != null)
              _buildInfoRow(
                context,
                AppLocalizations.of(context)!.registrationNumber,
                quote.regNo!,
              ),
            if (quote.vehicleMake != null)
              _buildInfoRow(
                context,
                AppLocalizations.of(context)!.make,
                quote.vehicleMake!,
              ),
            if (quote.vehicleModel != null)
              _buildInfoRow(
                context,
                AppLocalizations.of(context)!.model,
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
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.premiumAmount,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            if (premium?.grossPremium != null)
              _buildInfoRow(
                context,
                AppLocalizations.of(context)!.grossAmount,
                '${premium!.grossPremium} SAR',
              ),
            if (premium?.totalExcludingVat != null)
              _buildInfoRow(
                context,
                AppLocalizations.of(context)!.premiumAmount,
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
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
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
        child: Text(AppLocalizations.of(context)!.cancelQuotation),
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
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.cancelQuotation),
        content: Text(AppLocalizations.of(context)!.cancelQuotationConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context)!.back),
          ),
          TextButton(
            onPressed: () {
              quotesProvider.cancelQuote(quote.quotationNumber);
              Navigator.of(context).pop();
              context.pop(); // Go back to list
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context)!.quotationCancelled),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: Text(
              AppLocalizations.of(context)!.cancel,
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

