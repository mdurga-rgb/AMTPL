import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ionicons/ionicons.dart';
import '../../../config/theme.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/providers/theme_provider.dart';
import 'package:easy_localization/easy_localization.dart';
class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    return Consumer2<LanguageProvider, ThemeProvider>(
      builder: (context, languageProvider, themeProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: onTap,
            backgroundColor: AppColors.surface,
            indicatorColor: themeProvider.primaryColor.withOpacity(0.2),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              NavigationDestination(
                icon: Icon(
                  currentIndex == 0 ? Ionicons.home : Ionicons.home_outline,
                  color: currentIndex == 0
                      ? themeProvider.primaryColor
                      : AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Ionicons.home,
                  color: themeProvider.primaryColor,
                ),
                label: 'Home'.tr(),
              ),
              NavigationDestination(
                icon: Icon(
                  currentIndex == 1
                      ? Ionicons.document_text
                      : Ionicons.document_text_outline,
                  color: currentIndex == 1
                      ? themeProvider.primaryColor
                      : AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Ionicons.document_text,
                  color: themeProvider.primaryColor,
                ),
                label: 'Claim'.tr(),
              ),
              NavigationDestination(
                icon: Icon(
                  currentIndex == 2
                      ? Ionicons.bookmark
                      : Ionicons.bookmark_outline,
                  color: currentIndex == 2
                      ? themeProvider.primaryColor
                      : AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Ionicons.bookmark,
                  color: themeProvider.primaryColor,
                ),
                label: 'Quotations'.tr(),
              ),
              NavigationDestination(
                icon: Icon(
                  currentIndex == 3
                      ? Ionicons.documents
                      : Ionicons.documents_outline,
                  color: currentIndex == 3
                      ? themeProvider.primaryColor
                      : AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Ionicons.documents,
                  color: themeProvider.primaryColor,
                ),
                label: 'Policies'.tr(),
              ),
              NavigationDestination(
                icon: Icon(
                  currentIndex == 4 ? Ionicons.person : Ionicons.person_outline,
                  color: currentIndex == 4
                      ? themeProvider.primaryColor
                      : AppColors.textSecondary,
                ),
                selectedIcon: Icon(
                  Ionicons.person,
                  color: themeProvider.primaryColor,
                ),
                label: 'Profile'.tr(),
              ),
            ],
          ),
        );
      },
    );
  }
}