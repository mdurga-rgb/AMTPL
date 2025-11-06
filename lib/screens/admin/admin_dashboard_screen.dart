import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:ionicons/ionicons.dart';
import '../../core/providers/admin_auth_provider.dart';
import '../../config/theme.dart';
import 'widgets/admin_navigation_rail.dart';
import 'widgets/admin_settings.dart';
import 'widgets/admin_logos_new.dart';
import 'widgets/admin_hero_slideshow.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  final List<AdminNavigationItem> _navigationItems = [
    AdminNavigationItem(
      icon: Ionicons.settings_outline,
      selectedIcon: Ionicons.settings,
      label: 'Settings',
      route: '/admin/settings',
    ),
    AdminNavigationItem(
      icon: Ionicons.image_outline,
      selectedIcon: Ionicons.image,
      label: 'Logos',
      route: '/admin/logos',
    ),
    AdminNavigationItem(
      icon: Ionicons.images_outline,
      selectedIcon: Ionicons.images,
      label: 'Hero Section',
      route: '/admin/hero-section',
    ),
  ];

  void _onDestinationSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 0:
        return const AdminSettings();
      case 1:
        return const AdminLogosNew();
      case 2:
        return const AdminHeroSlideshow();
      default:
        return const AdminSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminAuthProvider>(
      builder: (context, adminAuthProvider, child) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Row(
            children: [
              // Navigation Rail
              AdminNavigationRail(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _onDestinationSelected,
                navigationItems: _navigationItems,
              ),

              // Main Content
              Expanded(
                child: Column(
                  children: [
                    // App Bar
                    Container(
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.border,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 16),
                          // Page Title
                          Text(
                            _navigationItems[_selectedIndex].label,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          // Admin Info
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: AppColors.primary.withOpacity(0.1),
                                child: Text(
                                  adminAuthProvider.currentAdmin?.initials ?? 'A',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    adminAuthProvider.currentAdmin?.displayName ?? 'Admin',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    'Administrator',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 16),
                              // Logout Button
                              IconButton(
                                onPressed: () async {
                                  await adminAuthProvider.logout();
                                  if (mounted) {
                                    context.go('/admin');
                                  }
                                },
                                icon: const Icon(Ionicons.log_out_outline),
                                tooltip: 'Logout',
                              ),
                              const SizedBox(width: 16),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Content Area
                    Expanded(
                      child: _buildContent(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class AdminNavigationItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String route;

  AdminNavigationItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.route,
  });
}
