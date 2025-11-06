import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../l10n/app_localizations.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../config/theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Load user data from storage when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).loadUserFromStorage();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, AuthProvider, ThemeProvider>(
      builder: (context, languageProvider, authProvider, themeProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: SafeArea(
              child:
                  authProvider.currentUser != null
                      ? _buildProfileContent(
                        context,
                        authProvider,
                        themeProvider,
                      )
                      : _buildLoadingState(context, themeProvider),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingState(BuildContext context, ThemeProvider themeProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: themeProvider.primaryColor),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.loading,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildProfileContent(
    BuildContext context,
    AuthProvider authProvider,
    ThemeProvider themeProvider,
  ) {
    final user = authProvider.currentUser!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
        children: [
          // Header Section
          _buildHeaderSection(context, user, themeProvider),

          const SizedBox(height: 24),

          // Personal Information Section
          _buildPersonalInfoSection(context, user, themeProvider),

          const SizedBox(height: 24),

          // Settings Section
          _buildSettingsSection(context, themeProvider),

          const SizedBox(height: 24),

          // Logout Section
          _buildLogoutSection(context, authProvider, themeProvider),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(
    BuildContext context,
    dynamic user,
    ThemeProvider themeProvider,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            themeProvider.primaryColor,
            themeProvider.primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: themeProvider.primaryColor.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Avatar
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                user.initials,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: themeProvider.primaryColor,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Name
          Text(
            user.displayName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.background,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          // Registration Number
          if (user.regno != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.background.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${AppLocalizations.of(context)!.registrationNumber}: ${user.regno}',
                style: const TextStyle(
                  color: AppColors.background,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfoSection(
    BuildContext context,
    dynamic user,
    ThemeProvider themeProvider,
  ) {
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        Text(
          AppLocalizations.of(context)!.personalInformation,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 16),

        // Info Cards
        if (user.iqamaNo != null && user.iqamaNo != user.identityNo)
          _buildInfoCard(
            context,
            Ionicons.card_outline,
            AppLocalizations.of(context)!.iqamaNumber,
            user.iqamaNo ?? 'N/A',
            themeProvider,
          ),

        const SizedBox(height: 12),

        _buildInfoCard(
          context,
          Ionicons.call_outline,
          AppLocalizations.of(context)!.mobileNumber,
          user.mobileNo ?? 'N/A',
          themeProvider,
        ),

        const SizedBox(height: 12),

        _buildInfoCard(
          context,
          Ionicons.mail_outline,
          AppLocalizations.of(context)!.emailAddress,
          user.emailId ?? 'N/A',
          themeProvider,
        ),

        const SizedBox(height: 12),

        _buildInfoCard(
          context,
          Ionicons.card,
          AppLocalizations.of(context)!.identityNumber,
          user.identityNo ?? 'N/A',
          themeProvider,
        ),

        if (user.lastVisited != null) ...[
          const SizedBox(height: 12),

          _buildInfoCard(
            context,
            Ionicons.time_outline,
            AppLocalizations.of(context)!.lastVisited,
            user.lastVisited!,
            themeProvider,
          ),
        ],

        if (user.createdAt != null) ...[
          const SizedBox(height: 12),

          _buildInfoCard(
            context,
            Ionicons.calendar_outline,
            AppLocalizations.of(context)!.memberSince,
            _formatDate(user.createdAt!),
            themeProvider,
          ),
        ],
      ],
    );
  }

  Widget _buildInfoCard(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    ThemeProvider themeProvider,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: themeProvider.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: themeProvider.primaryColor, size: 24),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection(
    BuildContext context,
    ThemeProvider themeProvider,
  ) {
    return Column(
      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
      children: [
        Text(
          AppLocalizations.of(context)!.settings,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 16),

        _buildSettingsCard(
          context,
          Ionicons.language,
          AppLocalizations.of(context)!.language,
          'English / العربية',
          themeProvider,
          () {
            // TODO: Navigate to language settings
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Language settings coming soon'),
                backgroundColor: themeProvider.primaryColor,
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        _buildSettingsCard(
          context,
          Ionicons.color_palette_outline,
          AppLocalizations.of(context)!.theme,
          'Light Theme',
          themeProvider,
          () {
            // TODO: Navigate to theme settings
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Theme settings coming soon'),
                backgroundColor: themeProvider.primaryColor,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSettingsCard(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    ThemeProvider themeProvider,
    VoidCallback onTap,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: themeProvider.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: themeProvider.primaryColor,
                    size: 24,
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                      context,
                    ),
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                Icon(
                  Ionicons.chevron_forward,
                  color: AppColors.textSecondary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutSection(
    BuildContext context,
    AuthProvider authProvider,
    ThemeProvider themeProvider,
  ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.logout.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.logout.withOpacity(0.3)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _showLogoutDialog(context, authProvider),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.logout.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Ionicons.log_out_outline, color: AppColors.logout, size: 24),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: Text(
                    AppLocalizations.of(context)!.logout,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.logout,
                    ),
                  ),
                ),

                const Icon(
                  Ionicons.chevron_forward,
                  color: AppColors.logout,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(AppLocalizations.of(context)!.logout),
            content: Text(AppLocalizations.of(context)!.logoutConfirm),
            actions: [
              TextButton(
                onPressed: () => NavigationHelper.safePop(context),
                child: Text(AppLocalizations.of(context)!.cancel),
              ),
              TextButton(
                onPressed: () async {
                  NavigationHelper.safePop(context);
                  await authProvider.logout();
                  if (mounted) {
                    if (mounted) {
                      context.go('/');
                    }
                  }
                },
                child: Text(
                  AppLocalizations.of(context)!.logout,
                  style: const TextStyle(color: AppColors.logout),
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
