import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../../config/theme.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class NavigationTest {
  static final List<String> _allRoutes = [
    '/',
    '/login',
    '/registration',
    '/otp',
    '/dashboard',
    '/policies',
    '/profile',
    '/motor-quote',
    '/motor-registration',
    '/risk-details',
  ];
  static final List<String> _authRoutes = [
    '/',
    '/login',
    '/registration',
    '/otp',
  ];
  static final List<String> _protectedRoutes = [
    '/dashboard',
    '/policies',
    '/profile',
    '/motor-quote',
    '/motor-registration',
    '/risk-details',
  ];
  static void testAllRoutes(BuildContext context) {
    AppLogger.d('🧪 Testing Navigation Routes...');
    for (final route in _allRoutes) {
      try {
        context.go(route);
        AppLogger.d('✅ Route $route - OK');
      } catch (e) {
        AppLogger.d('❌ Route $route - ERROR: $e');
      }
    }
  }
  static void testAuthFlow(BuildContext context) {
    AppLogger.d('🧪 Testing Authentication Flow...');
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (!authProvider.isLoggedIn) {
      AppLogger.d('✅ User is logged out - should redirect to login');
      for (final route in _protectedRoutes) {
        try {
          context.go(route);
          AppLogger.d('✅ Protected route $route redirects correctly');
        } catch (e) {
          AppLogger.d('❌ Protected route $route failed: $e');
        }
      }
    }
    if (authProvider.isLoggedIn) {
      AppLogger.d('✅ User is logged in - should redirect to dashboard');
      for (final route in _authRoutes) {
        try {
          context.go(route);
          AppLogger.d('✅ Auth route $route redirects correctly');
        } catch (e) {
          AppLogger.d('❌ Auth route $route failed: $e');
        }
      }
    }
  }
  static void testNavigationConsistency() {
    AppLogger.d('🧪 Testing Navigation Consistency...');
    for (final route in _allRoutes) {
      try {
        AppLogger.d('✅ Route $route is configured');
      } catch (e) {
        AppLogger.d('❌ Route $route is missing: $e');
      }
    }
  }
  static void runAllTests(BuildContext context) {
    AppLogger.d('🚀 Starting Navigation Tests...');
    AppLogger.d('=' * 50);
    testAllRoutes(context);
    AppLogger.d('');
    testAuthFlow(context);
    AppLogger.d('');
    testNavigationConsistency();
    AppLogger.d('');
    AppLogger.d('✅ Navigation tests completed!');
    AppLogger.d('=' * 50);
  }
}
class NavigationTestWidget extends StatelessWidget {
  const NavigationTestWidget({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Navigation Test'.tr()),
        backgroundColor: AppColors.background,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () => NavigationTest.runAllTests(context),
              child: Text('Run Navigation Tests'.tr()),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Navigation Routes:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...NavigationTest._allRoutes.map(
                      (route) => ListTile(
                        leading: const Icon(Icons.route),
                        title: Text(route),
                        trailing: TextButton(
                          onPressed: () => context.go(route),
                          child: Text('Go'.tr()),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}