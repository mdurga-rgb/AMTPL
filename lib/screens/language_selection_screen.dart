import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../l10n/app_localizations.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/providers/branding_provider.dart';
import '../config/app_constants.dart';
import '../config/theme.dart';

class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, ThemeProvider, BrandingProvider>(
      builder: (context, languageProvider, themeProvider, brandingProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // App Logo/Title
                    Container(
                      margin: const EdgeInsets.only(bottom: 60),
                      child: _buildAppBranding(context, brandingProvider, themeProvider),
                    ),

                    // Language Selection Title
                    Text(
                      AppLocalizations.of(context)!.selectLanguage,
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 40),

                    // Language Selection Buttons
                    Column(
                      children: [
                        // English Button
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: ElevatedButton(
                            onPressed: () async {
                              await languageProvider.setEnglish();
                              if (context.mounted) {
                                context.go('/login');
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: themeProvider.primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.language, color: AppColors.background),
                                const SizedBox(width: 12),
                                Text(
                                  AppLocalizations.of(context)!.english,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.background,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Arabic Button
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: ElevatedButton(
                            onPressed: () async {
                              await languageProvider.setArabic();
                              if (context.mounted) {
                                context.go('/login');
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: themeProvider.primaryColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.language, color: AppColors.background),
                                const SizedBox(width: 12),
                                Text(
                                  AppLocalizations.of(context)!.arabic,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.background,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 60),

                    // Footer
                    Text(
                      'Version ${AppConstants.appVersion}',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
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

  Widget _buildAppBranding(BuildContext context, BrandingProvider brandingProvider, ThemeProvider themeProvider) {
    // Use the local logo image instead of text or network images
    return Image.asset(
      'assets/2.png',
      height: 240, // Doubled from 120 to 240
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        // Fallback to default icon if image fails to load
        return _buildDefaultIcon(themeProvider);
      },
    );
  }

  Widget _buildDefaultIcon(ThemeProvider themeProvider) {
    return Column(
      children: [
        Icon(
          Icons.security,
          size: 80,
          color: themeProvider.primaryColor,
        ),
        const SizedBox(height: 16),
        Text(
          'AMTPL',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: themeProvider.primaryColor,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
