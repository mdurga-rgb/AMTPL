import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/claims_provider.dart';
import '../../config/theme.dart';
import '../widgets/language_toggle_button.dart';
import 'package:easy_localization/easy_localization.dart';
class ClaimStatusSearchScreen extends StatefulWidget {
  const ClaimStatusSearchScreen({super.key});
  @override
  State<ClaimStatusSearchScreen> createState() =>
      _ClaimStatusSearchScreenState();
}
class _ClaimStatusSearchScreenState extends State<ClaimStatusSearchScreen> {
  final TextEditingController _referenceNumberController =
      TextEditingController();
  @override
  void initState() {
    super.initState();
  }
  @override
  void dispose() {
    _referenceNumberController.dispose();
    super.dispose();
  }
  Future<void> _performSearch() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final claimsProvider = Provider.of<ClaimsProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(
      context,
      listen: false,
    );
    if (authProvider.currentUser?.identityNo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please login first'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final claimRefNumber = _referenceNumberController.text.trim();
    if (claimRefNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please enter reference number'.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final success = await claimsProvider.fetchClaimStatus(
      authProvider.currentUser!.identityNo!,
      claimRefNumber,
    );
    if (success && claimsProvider.claimStatus != null) {
      final status = claimsProvider.claimStatus!;
      final hasData =
          status.claimRefNumber != null ||
          status.claimNumber != null ||
          status.policyNumber != null;
      if (hasData) {
        if (mounted) {
          context.push('/claims/status/$claimRefNumber');
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'No claim data found. Please verify the reference number and try again.'.tr(),
              ),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 4),
            ),
          );
        }
      }
    } else {
      if (mounted) {
        final errorMessage = claimsProvider.error;
        String displayMessage;
        if (errorMessage != null &&
            (errorMessage.toUpperCase().contains('NO_DATA_FOUND') ||
                errorMessage.toUpperCase().contains('NOT FOUND'.tr()))) {
          displayMessage = 'No claim data found. Please verify the reference number and try again.'.tr();
        } else {
          displayMessage =
              errorMessage ??
              'An error occurred while searching for claim status'.tr();
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(displayMessage),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer4<
      LanguageProvider,
      AuthProvider,
      ThemeProvider,
      ClaimsProvider
    >(
      builder: (
        context,
        languageProvider,
        authProvider,
        themeProvider,
        claimsProvider,
        child,
      ) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Text(
                'Search Claim Status'.tr(),
              ),
              backgroundColor: themeProvider.primaryColor,
              foregroundColor: Colors.white,
              actions: const [LanguageToggleButton()],
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildReferenceNumberForm(
                      context,
                      themeProvider,
                      languageProvider,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed:
                          claimsProvider.isLoading ? null : _performSearch,
                      icon:
                          claimsProvider.isLoading
                              ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                              : const Icon(Ionicons.search_outline),
                      label: Text(
                        'Search'.tr(),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeProvider.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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
  Widget _buildReferenceNumberForm(
    BuildContext context,
    ThemeProvider themeProvider,
    LanguageProvider languageProvider,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reference Number'.tr(),
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _referenceNumberController,
              decoration: InputDecoration(
                hintText: 'Enter reference number'.tr(),
                prefixIcon: const Icon(Ionicons.document_text_outline),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}