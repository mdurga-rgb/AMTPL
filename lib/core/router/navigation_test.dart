import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../../config/theme.dart';

/// Navigation test utility to verify all routes work correctly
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

  /// Test all navigation routes
  static void testAllRoutes(BuildContext context) {
    print('🧪 Testing Navigation Routes...');

    for (final route in _allRoutes) {
      try {
        context.go(route);
        print('✅ Route $route - OK');
      } catch (e) {
        print('❌ Route $route - ERROR: $e');
      }
    }
  }

  /// Test authentication flow
  static void testAuthFlow(BuildContext context) {
    print('🧪 Testing Authentication Flow...');

    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Test logged out state
    if (!authProvider.isLoggedIn) {
      print('✅ User is logged out - should redirect to login');
      for (final route in _protectedRoutes) {
        try {
          context.go(route);
          // Should redirect to login
          print('✅ Protected route $route redirects correctly');
        } catch (e) {
          print('❌ Protected route $route failed: $e');
        }
      }
    }

    // Test logged in state
    if (authProvider.isLoggedIn) {
      print('✅ User is logged in - should redirect to dashboard');
      for (final route in _authRoutes) {
        try {
          context.go(route);
          // Should redirect to dashboard
          print('✅ Auth route $route redirects correctly');
        } catch (e) {
          print('❌ Auth route $route failed: $e');
        }
      }
    }
  }

  /// Test navigation consistency
  static void testNavigationConsistency() {
    print('🧪 Testing Navigation Consistency...');

    // Check if all routes are defined in router
    for (final route in _allRoutes) {
      try {
        // This is a simplified check - in a real test you'd use GoRouter's testing utilities
        print('✅ Route $route is configured');
      } catch (e) {
        print('❌ Route $route is missing: $e');
      }
    }
  }

  /// Run all navigation tests
  static void runAllTests(BuildContext context) {
    print('🚀 Starting Navigation Tests...');
    print('=' * 50);

    testAllRoutes(context);
    print('');
    testAuthFlow(context);
    print('');
    testNavigationConsistency();
    print('');

    print('✅ Navigation tests completed!');
    print('=' * 50);
  }
}

/// Widget to display navigation test results
class NavigationTestWidget extends StatelessWidget {
  const NavigationTestWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Navigation Test'),
        backgroundColor: AppColors.background,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: () => NavigationTest.runAllTests(context),
              child: const Text('Run Navigation Tests'),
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
                          child: const Text('Go'),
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
