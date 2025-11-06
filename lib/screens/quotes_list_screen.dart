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

class QuotesListScreen extends StatelessWidget {
  const QuotesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer3<QuotesProvider, LanguageProvider, ThemeProvider>(
      builder: (context, quotesProvider, languageProvider, themeProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              elevation: 0,
              title: Text(AppLocalizations.of(context)!.myQuotes),
              actions: const [LanguageToggleButton()],
            ),
            body: quotesProvider.quotes.isEmpty
                ? _buildEmptyState(context)
                : _buildQuotesList(context, quotesProvider),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.description_outlined,
            size: 80,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.noQuotesFound,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.noQuotesMessage,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuotesList(BuildContext context, QuotesProvider quotesProvider) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: quotesProvider.quotes.length,
      itemBuilder: (context, index) {
        final quote = quotesProvider.quotes[index];
        return _buildQuoteCard(context, quote, quotesProvider);
      },
    );
  }

  Widget _buildQuoteCard(
    BuildContext context,
    Quote quote,
    QuotesProvider quotesProvider,
  ) {
    final isCancelled = quote.status == 'cancelled';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () => context.push('/quote-details/${quote.quotationNumber}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                          '${AppLocalizations.of(context)!.quotationNumber}: ${quote.quotationNumber}',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        if (quote.vehicleMake != null || quote.vehicleModel != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${quote.vehicleMake ?? ''} ${quote.vehicleModel ?? ''}'.trim(),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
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
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${AppLocalizations.of(context)!.created}: ${_formatDate(quote.createdAt)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  if (!isCancelled)
                    TextButton(
                      onPressed: () => _showCancelDialog(context, quote, quotesProvider),
                      child: Text(
                        AppLocalizations.of(context)!.cancel,
                        style: const TextStyle(color: AppColors.error),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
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
}


