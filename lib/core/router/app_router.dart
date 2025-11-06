import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/providers/auth_provider.dart';
import '../../config/theme.dart';
import '../../screens/language_selection_screen.dart';
import '../../screens/login_screen.dart';
import '../../screens/registration_screen.dart';
import '../../screens/otp_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/policies_screen.dart';
import '../../screens/profile_screen.dart';
import '../../screens/motor_quote_screen.dart';
import '../../screens/motor_registration_screen.dart';
import '../../screens/medmal_screen.dart';
import '../../screens/medmal_premium_screen.dart';
import '../../screens/risk_details_screen.dart';
import '../../screens/premium_details_screen.dart';
import '../../screens/payment_screen.dart';
import '../../screens/quotes_list_screen.dart';
import '../../screens/quote_details_screen.dart';
import '../../screens/payment_test_screen.dart';
import '../../screens/admin/admin_login_screen.dart';
import '../../screens/admin/admin_dashboard_screen.dart';
import '../../core/providers/admin_auth_provider.dart';
import 'navigation_test.dart';
import '../../screens/medmal_cover_info_screen.dart';
import '../../screens/medmal_insured_info_screen.dart';
import '../../screens/medmal_review_screen.dart';
import '../../screens/medmal_payment_screen.dart';
import '../../screens/payment_response_screen.dart';
import '../../screens/travel_form_screen.dart';
import '../../screens/travel_members_screen.dart';
import '../../screens/travel_plan_selection_screen.dart';
import '../../screens/travel_premium_screen.dart';
import '../../screens/travel_insured_info_screen.dart';
import '../../screens/travel_review_screen.dart';
import '../../screens/travel_payment_screen.dart';
import '../../screens/endorsements/change_general_info_screen.dart';
import '../../screens/endorsements/motor_cancellation_screen.dart';
import '../../screens/endorsements/medmal_cancellation_screen.dart';
import '../../screens/endorsements/update_sequence_screen.dart';
import '../../screens/endorsements/change_hospital_profession_screen.dart';

class AppRouter {
  static final GoRouter _router = GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final adminAuthProvider = Provider.of<AdminAuthProvider>(context, listen: false);
      final isLoggedIn = authProvider.isLoggedIn;
      final isAdminLoggedIn = adminAuthProvider.isLoggedIn;
      final currentLocation = state.matchedLocation;

      // Define auth routes that don't require authentication
      final isOnAuthRoute =
          currentLocation == '/' ||
          currentLocation == '/login' ||
          currentLocation == '/registration' ||
          currentLocation == '/otp' ||
          currentLocation == '/medmal-premium'; // Add premium route for demo purposes

      // Define admin routes
      final isOnAdminRoute = currentLocation.startsWith('/admin');

      // Handle admin routes
      if (isOnAdminRoute) {
        if (currentLocation == '/admin') {
          // Admin login page - no redirect needed
          return null;
        } else {
          // Other admin routes - check if admin is logged in
          if (!isAdminLoggedIn) {
            return '/admin';
          }
          return null;
        }
      }

      // Handle regular app routes
      // If user is logged in and trying to access auth routes, redirect to dashboard
      if (isLoggedIn && isOnAuthRoute) {
        return '/dashboard';
      }

      // If user is not logged in and trying to access protected routes, redirect to login
      if (!isLoggedIn && !isOnAuthRoute) {
        return '/login';
      }

      return null; // No redirect needed
    },
    routes: [
      // Language Selection Route
      GoRoute(
        path: '/',
        name: 'language-selection',
        builder: (context, state) => const LanguageSelectionScreen(),
      ),

      // Authentication Routes
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/registration',
        name: 'registration',
        builder: (context, state) => const RegistrationScreen(),
      ),
      GoRoute(
        path: '/otp',
        name: 'otp',
        builder: (context, state) => const OtpScreen(),
      ),

      // Main App Routes
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/policies',
        name: 'policies',
        builder: (context, state) => const PoliciesScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/motor-quote',
        name: 'motor-quote',
        builder: (context, state) => const MotorQuoteScreen(),
      ),
      GoRoute(
        path: '/motor-registration',
        name: 'motor-registration',
        builder: (context, state) => const MotorRegistrationScreen(),
      ),
      GoRoute(
        path: '/medmal',
        name: 'medmal',
        builder: (context, state) => const MedmalScreen(),
      ),
      GoRoute(
        path: '/medmal-premium',
        name: 'medmal-premium',
        builder: (context, state) => const MedmalPremiumScreen(),
      ),
      GoRoute(
        path: '/risk-details',
        name: 'risk-details',
        builder: (context, state) => const RiskDetailsScreen(),
      ),
      GoRoute(
        path: '/premium-details',
        name: 'premium-details',
        builder: (context, state) => const PremiumDetailsScreen(),
      ),
      GoRoute(
        path: '/quotes',
        name: 'quotes',
        builder: (context, state) => const QuotesListScreen(),
      ),
      GoRoute(
        path: '/quote-details/:number',
        name: 'quote-details',
        builder: (context, state) {
          final number = state.pathParameters['number'] ?? '';
          return QuoteDetailsScreen(quotationNumber: number);
        },
      ),
      GoRoute(
        path: '/payment',
        name: 'payment',
        builder: (context, state) => const PaymentScreen(),
      ),
      GoRoute(
        path: '/payment-test',
        name: 'payment-test',
        builder: (context, state) => const PaymentTestScreen(),
      ),
      GoRoute(
        path: '/medmal-cover-info',
        name: 'medmal-cover-info',
        builder: (context, state) => const MedmalCoverInfoScreen(),
      ),
      GoRoute(
        path: '/medmal-insured-info',
        name: 'medmal-insured-info',
        builder: (context, state) => const MedmalInsuredInfoScreen(),
      ),
      GoRoute(
        path: '/medmal-review',
        name: 'medmal-review',
        builder: (context, state) => const MedmalReviewScreen(),
      ),
      GoRoute(
        path: '/medmal-payment',
        name: 'medmal-payment',
        builder: (context, state) => const MedmalPaymentScreen(),
      ),
      GoRoute(
        path: '/payment-response',
        name: 'payment-response',
        builder: (context, state) {
          // Extract success flag and transaction data from query params
          final successParam = state.uri.queryParameters['success'] ?? 'true';
          final isSuccess = successParam.toLowerCase() == 'true';
          
          // Build transaction data map from query parameters
          final transactionData = <String, dynamic>{};
          if (state.uri.queryParameters.containsKey('merchant_ref')) {
            transactionData['merchant_reference'] = Uri.decodeComponent(
              state.uri.queryParameters['merchant_ref'] ?? '',
            );
          }
          if (state.uri.queryParameters.containsKey('response_code')) {
            transactionData['response_code'] = Uri.decodeComponent(
              state.uri.queryParameters['response_code'] ?? '',
            );
          }
          if (state.uri.queryParameters.containsKey('fort_id')) {
            transactionData['fort_id'] = Uri.decodeComponent(
              state.uri.queryParameters['fort_id'] ?? '',
            );
          }
          if (state.uri.queryParameters.containsKey('response_message')) {
            transactionData['response_message'] = Uri.decodeComponent(
              state.uri.queryParameters['response_message'] ?? '',
            );
          }
          
          return PaymentResponseScreen(
            transactionData: transactionData.isNotEmpty ? transactionData : null,
            isSuccess: isSuccess,
          );
        },
      ),
      
      // Travel Insurance Routes
      GoRoute(
        path: '/travel',
        name: 'travel',
        builder: (context, state) => const TravelFormScreen(),
      ),
      GoRoute(
        path: '/travel-members',
        name: 'travel-members',
        builder: (context, state) => const TravelMembersScreen(),
      ),
      GoRoute(
        path: '/travel-plan-selection',
        name: 'travel-plan-selection',
        builder: (context, state) => const TravelPlanSelectionScreen(),
      ),
      GoRoute(
        path: '/travel-premium',
        name: 'travel-premium',
        builder: (context, state) => const TravelPremiumScreen(),
      ),
      GoRoute(
        path: '/travel-insured-info',
        name: 'travel-insured-info',
        builder: (context, state) => const TravelInsuredInfoScreen(),
      ),
      GoRoute(
        path: '/travel-review',
        name: 'travel-review',
        builder: (context, state) => const TravelReviewScreen(),
      ),
      GoRoute(
        path: '/travel-payment',
        name: 'travel-payment',
        builder: (context, state) => const TravelPaymentScreen(),
      ),

      // Endorsements Routes
      GoRoute(
        path: '/endorsements/change-general-info',
        name: 'change-general-info',
        builder: (context, state) => const ChangeGeneralInfoScreen(),
      ),
      GoRoute(
        path: '/endorsements/motor-cancellation',
        name: 'motor-cancellation',
        builder: (context, state) => const MotorCancellationScreen(),
      ),
      GoRoute(
        path: '/endorsements/medmal-cancellation',
        name: 'medmal-cancellation',
        builder: (context, state) => const MedmalCancellationScreen(),
      ),
      GoRoute(
        path: '/endorsements/update-sequence',
        name: 'update-sequence',
        builder: (context, state) => const UpdateSequenceScreen(),
      ),
      GoRoute(
        path: '/endorsements/change-hospital-profession',
        name: 'change-hospital-profession',
        builder: (context, state) => const ChangeHospitalProfessionScreen(),
      ),

      // Admin Routes
      GoRoute(
        path: '/admin',
        name: 'admin-login',
        builder: (context, state) => const AdminLoginScreen(),
      ),
      GoRoute(
        path: '/admin/dashboard',
        name: 'admin-dashboard',
        builder: (context, state) => const AdminDashboardScreen(),
      ),

      // Development route for navigation testing
      GoRoute(
        path: '/nav-test',
        name: 'nav-test',
        builder: (context, state) => const NavigationTestWidget(),
      ),
    ],
    errorBuilder: (context, state) {
      // Handle navigation errors gracefully
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              Text(
                'Page not found: ${state.matchedLocation}',
                style: const TextStyle(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/dashboard'),
                child: const Text('Go to Dashboard'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.go('/'),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      );
    },
  );

  static GoRouter get router => _router;
}
