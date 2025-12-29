import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/theme_provider.dart';
import '../../core/providers/branding_provider.dart';
import '../../core/services/storage_service.dart';
import '../widgets/language_toggle_button.dart';
import '../../core/utils/rtl_helper.dart';
import '../../core/utils/navigation_helper.dart';
import '../../config/theme.dart';
import '../../core/utils/app_logger.dart';
import 'widgets/bottom_nav_bar.dart';
import '../../widgets/hero_slideshow_widget.dart';
import '../../widgets/banner_widget.dart';
import '../../models/banner_model.dart';
import '../../core/providers/home_icons_provider.dart';
import '../../models/home_insurance_icon_model.dart';
import '../../core/providers/medical_provider.dart';
import '../../core/providers/travel_provider.dart';
import '../../core/providers/motor_insurance_provider.dart';
import '../../core/providers/medmal_provider.dart';
import '../../core/providers/domestic_helper_provider.dart';
import '../../lightweight_image_widget.dart';
import '../../widgets/footer_contact_us_widget.dart';
import '../../widgets/article_card_widget.dart';
import '../../core/providers/article_provider.dart';
import '../profile_screen.dart';
import '../policies_screen.dart';
import '../claims_screen.dart';
import '../quotes_list_screen.dart';
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}
class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  bool? _previousLoginState;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _clearAllProviders(context);
      }
    });
  }
  void _clearAllProviders(BuildContext context) {
    AppLogger.d(
      '🧹 [DASHBOARD] Clearing all insurance providers for fresh start',
    );
    final travelProvider = Provider.of<TravelProvider>(context, listen: false);
    travelProvider.clear();
    final motorProvider = Provider.of<MotorInsuranceProvider>(
      context,
      listen: false,
    );
    motorProvider.clear();
    final medicalProvider = Provider.of<MedicalProvider>(
      context,
      listen: false,
    );
    medicalProvider.reset();
    final medmalProvider = Provider.of<MedmalProvider>(context, listen: false);
    medmalProvider.clearForm();
    final domesticProvider = Provider.of<DomesticHelperProvider>(
      context,
      listen: false,
    );
    domesticProvider.clear();
    AppLogger.d('✅ [DASHBOARD] All providers cleared');
  }
  void _onTabTapped(
    int index,
    BuildContext context,
    AuthProvider authProvider,
  ) {
    if (index == 0) {
      setState(() {
        _currentIndex = index;
      });
      return;
    }
    if (!authProvider.isLoggedIn) {
      String route;
      switch (index) {
        case 1:
          route = '/claims';
          break;
        case 2:
          route = '/quotes';
          break;
        case 3:
          route = '/policies';
          break;
        case 4:
          route = '/profile';
          break;
        default:
          route = '/dashboard';
      }
      StorageService.saveIntendedDestination(route);
      context.go('/login');
      return;
    }
    setState(() {
      _currentIndex = index;
    });
  }
  Widget _buildHomeTab() {
    return Consumer3<LanguageProvider, ThemeProvider, HomeIconsProvider>(
      builder: (
        context,
        languageProvider,
        themeProvider,
        iconsProvider,
        child,
      ) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: RtlHelper.getCrossAxisAlignment(context),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: AspectRatio(
                    aspectRatio: 5 / 3,
                    child: const HeroSlideshowWidget(
                      showControls: true,
                      showIndicators: true,
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                      context,
                    ),
                    children: [
                      Text(
                        'All'.tr(),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildFullImageActionCard(
                              context,
                              iconsProvider.getIconUrlByType('motor'),
                              'Motor Insurance'.tr(),
                              insuranceType: 'motor',
                              onTap: () => context.go('/motor-registration'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildFullImageActionCard(
                              context,
                              iconsProvider.getIconUrlByType('travel'),
                              'Travel Insurance'.tr(),
                              insuranceType: 'travel',
                              onTap: () => context.go('/travel'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _buildImageActionCard(
                              context,
                              iconsProvider.getIconUrlByType('policy_wording'),
                              'Policy Wording'.tr(),
                              onTap: () => context.go('/policy-wording'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildIconActionCard(
                              context,
                              Icons.feedback,
                              'Complaint'.tr(),
                              onTap: () => context.go('/complaint'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _buildIconActionCard(
                              context,
                              Icons.feedback,
                              'Feedback'.tr(),
                              onTap: () => context.go('/feedback'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox.shrink()
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const BannerWidget(
                  position: BannerPosition.belowQuickActions,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                const SizedBox(height: 24),
                Consumer<ArticleProvider>(
                  builder: (context, articleProvider, child) {
                    AppLogger.d(
                      'DEBUG: Dashboard - ArticleProvider state: isLoading=${articleProvider.isLoading}, articlesCount=${articleProvider.activeArticles.length}',
                    );
                    if (articleProvider.isLoading) {
                      AppLogger.d(
                        'DEBUG: Dashboard - Articles still loading, hiding section',
                      );
                      return const SizedBox.shrink();
                    }
                    final articles = articleProvider.activeArticles;
                    AppLogger.d(
                      'DEBUG: Dashboard - Articles list: ${articles.length} articles',
                    );
                    if (articles.isEmpty) {
                      AppLogger.d(
                        'DEBUG: Dashboard - No articles found, hiding section',
                      );
                      return const SizedBox.shrink();
                    }
                    AppLogger.d(
                      'DEBUG: Dashboard - Showing ${articles.length} articles',
                    );
                    return Column(
                      crossAxisAlignment: RtlHelper.getCrossAxisAlignment(
                        context,
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            'Articles'.tr(),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                  childAspectRatio: 0.65,
                                ),
                            itemCount: articles.length,
                            itemBuilder: (context, index) {
                              return ArticleCardWidget(
                                article: articles[index],
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    );
                  },
                ),
                const FooterContactUsWidget(),
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }
  Widget _buildFullImageActionCard(
    BuildContext context,
    String? imageUrl,
    String title, {
    String? insuranceType,
    VoidCallback? onTap,
  }) {
    final String imagePath =
        imageUrl != null && imageUrl.isNotEmpty
            ? imageUrl
            : insuranceType != null
            ? HomeInsuranceIconModel.getAssetFallback(insuranceType)
            : 'assets/homeicons/1.png';
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AspectRatio(
          aspectRatio: 794 / 1123,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadowLight,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LightweightImageWidget(
                imagePath: imagePath,
                fit: BoxFit.contain,
                borderRadius: BorderRadius.circular(20),
                errorWidget: _buildIconPlaceholder(),
              ),
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildImageActionCard(
    BuildContext context,
    String? imageUrl,
    String title, {
    VoidCallback? onTap,
  }) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child:
                    imageUrl != null && imageUrl.isNotEmpty
                        ? LightweightImageWidget(
                          imagePath: imageUrl,
                          fit: BoxFit.contain,
                          cacheWidth: 160,
                          cacheHeight: 160,
                          errorWidget: _buildIconPlaceholder(),
                        )
                        : _buildIconPlaceholder(),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildIconPlaceholder() {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.image_not_supported,
        size: 40,
        color: Colors.grey.shade400,
      ),
    );
  }
  Widget _buildIconActionCard(
    BuildContext context,
    IconData icon,
    String title, {
    VoidCallback? onTap,
  }) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: Icon(icon, size: 48, color: themeProvider.primaryColor),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildTabContent(AuthProvider authProvider) {
    if (_currentIndex == 0) {
      return _buildHomeTab();
    }
    if (!authProvider.isLoggedIn) {
      return const SizedBox.shrink();
    }
    switch (_currentIndex) {
      case 1:
        return const ClaimsScreen(hideBottomNavBar: true);
      case 2:
        return const QuotesListScreen(hideBottomNavBar: true);
      case 3:
        return const PoliciesScreen(hideBottomNavBar: true);
      case 4:
        return const ProfileScreen(hideBottomNavBar: true);
      default:
        return _buildHomeTab();
    }
  }
  Widget _buildPlaceholderTab(String title) {
    return Consumer2<LanguageProvider, ThemeProvider>(
      builder: (context, languageProvider, themeProvider, child) {
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Ionicons.construct,
                  size: 64,
                  color: themeProvider.primaryColor,
                ),
                const SizedBox(height: 16),
                Text(
                  '$title Coming Soon',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'This feature is under development',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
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
  @override
  Widget build(BuildContext context) {
    return Consumer4<
      LanguageProvider,
      AuthProvider,
      ThemeProvider,
      BrandingProvider
    >(
      builder: (
        context,
        languageProvider,
        authProvider,
        themeProvider,
        brandingProvider,
        child,
      ) {
        final isLoggedIn = authProvider.isLoggedIn;
        if (_previousLoginState == true && isLoggedIn == false) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _currentIndex = 0;
              });
            }
          });
        }
        _previousLoginState = isLoggedIn;
        return Directionality(
          textDirection: languageProvider.textDirection,
          child: PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (!didPop) {
                if (_currentIndex != 0) {
                  setState(() {
                    _currentIndex = 0;
                  });
                } else {
                  if (context.canPop()) {
                    context.pop();
                  }
                }
              }
            },
            child: Scaffold(
              backgroundColor: AppColors.background,
              appBar:
                  _currentIndex == 0
                      ? AppBar(
                        backgroundColor: AppColors.background,
                        elevation: 0,
                        title: SizedBox(
                          height: 60,
                          child: Image.asset(
                            'assets/ggi.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                        actions: [
                          const LanguageToggleButton(),
                          IconButton(
                            icon: const Icon(Ionicons.log_out_outline),
                            onPressed:
                                () => _showLogoutDialog(context, authProvider),
                          ),
                        ],
                      )
                      : null,
              body: SafeArea(
                bottom: true,
                child: _buildTabContent(authProvider),
              ),
              bottomNavigationBar: CustomBottomNavBar(
                currentIndex: _currentIndex,
                onTap: (index) => _onTabTapped(index, context, authProvider),
              ),
            ),
          ),
        );
      },
    );
  }
}