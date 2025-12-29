import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../core/providers/language_provider.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/theme_provider.dart';
import '../core/utils/rtl_helper.dart';
import '../core/utils/navigation_helper.dart';
import '../config/theme.dart';
import 'widgets/language_toggle_button.dart';
import 'dashboard/widgets/bottom_nav_bar.dart';
import 'package:easy_localization/easy_localization.dart';
class ProfileScreen extends StatefulWidget {
  final bool hideBottomNavBar;
  const ProfileScreen({
    super.key,
    this.hideBottomNavBar = false,
  });
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}
class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AuthProvider>(context, listen: false).loadUserFromStorage();
    });
  }
  void _onTabTapped(int index) {
    switch (index) {
      case 0:
        context.go('/dashboard');
        break;
      case 1:
        context.go('/claims');
        break;
      case 2:
        context.go('/quotes');
        break;
      case 3:
        context.go('/policies');
        break;
      case 4:
        break;
    }
  }
  @override
  Widget build(BuildContext context) {
    return Consumer3<LanguageProvider, AuthProvider, ThemeProvider>(
      builder: (context, languageProvider, authProvider, themeProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                context.go('/dashboard');
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.background,
                elevation: 0,
                automaticallyImplyLeading: false,
                title: Text('Profile'.tr()),
                actions: const [LanguageToggleButton()],
              ),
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
              bottomNavigationBar: widget.hideBottomNavBar
                  ? null
                  : CustomBottomNavBar(
                      currentIndex: 4,
                      onTap: _onTabTapped,
                    ),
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
            'Loading...'.tr(),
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
          _buildHeaderSection(context, user, themeProvider),
          const SizedBox(height: 24),
          _buildPersonalInfoSection(context, user, themeProvider),
          const SizedBox(height: 24),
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
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final fullName = user.getNameByLanguage(languageProvider.isArabic);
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
          Text(
            fullName,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppColors.background,
              height: 1.3,
            ),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text(
            user.identityNo ?? 'N/A',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.background,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          if (user.regno != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.background.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${'Registration Number'.tr()}: ${user.regno}',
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
          'Personal Information'.tr(),
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        if (user.iqamaNo != null && user.iqamaNo != user.identityNo)
          _buildInfoCard(
            context,
            Ionicons.card_outline,
            'IQAMA Number'.tr(),
            user.iqamaNo ?? 'N/A',
            themeProvider,
          ),
        const SizedBox(height: 12),
        _buildInfoCard(
          context,
          Ionicons.call_outline,
          'Mobile Number'.tr(),
          user.mobileNo ?? 'N/A',
          themeProvider,
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          context,
          Ionicons.mail_outline,
          'Email Address'.tr(),
          user.emailId ?? 'N/A',
          themeProvider,
        ),
        const SizedBox(height: 12),
        _buildInfoCard(
          context,
          Ionicons.card,
          'Identity Number'.tr(),
          user.identityNo ?? 'N/A',
          themeProvider,
        ),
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
                  child: Icon(Ionicons.log_out_outline, color: AppColors.logout, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Logout'.tr(),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.logout,
                    ),
                  ),
                ),
                Icon(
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
            title: Text('Logout'.tr()),
            content: Text('Are you sure you want to logout?'.tr()),
            actions: [
              TextButton(
                onPressed: () => NavigationHelper.safePop(context),
                child: Text('Cancel'.tr()),
              ),
              TextButton(
                onPressed: () async {
                  NavigationHelper.safePop(context);
                  await authProvider.logout();
                  if (mounted) {
                    context.go('/dashboard');
                  }
                },
                child: Text(
                  'Logout'.tr(),
                  style: TextStyle(color: AppColors.logout),
                ),
              ),
            ],
          ),
    );
  }
}