import 'package:amtpl/screens/feedback/feedback_screen.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/admin_auth_provider.dart';
import '../../core/services/storage_service.dart';
import '../../config/theme.dart';
import '../../screens/login_screen.dart';
import '../../screens/registration_screen.dart';
import '../../screens/otp_screen.dart';
import '../../screens/dashboard/dashboard_screen.dart';
import '../../screens/admin/admin_login_screen.dart';
import '../../screens/admin/admin_dashboard_screen.dart';
import '../../screens/admin/admin_hero_section_screen.dart';
import '../../screens/admin/admin_app_branding_screen.dart';
import '../../screens/admin/admin_home_icons_screen.dart';
import '../../screens/policies_screen.dart';
import '../../screens/profile_screen.dart';
import '../../screens/motor_quote_screen.dart';
import '../../screens/motor_registration_screen.dart';
import '../../screens/medmal_screen.dart';
import '../../screens/medmal_premium_screen.dart';
import '../../screens/risk_details_screen.dart';
import '../../screens/premium_details_screen.dart';
import '../../screens/uploads_information_screen.dart';
import '../../screens/requirements_confirmed_screen.dart';
import '../../screens/quotes_list_screen.dart';
import '../../screens/quote_details_screen.dart';
import 'navigation_test.dart';
import '../../screens/medmal_cover_info_screen.dart';
import '../../screens/medmal_insured_info_screen.dart';
import '../../screens/medmal_review_screen.dart';
import '../../screens/medmal_payment_screen.dart';
import '../../screens/travel_form_screen.dart';
import '../../screens/travel_premium_screen.dart';
import '../../screens/travel_member_details_screen.dart';
import '../../screens/travel_personal_details_screen.dart';
import '../../screens/travel_contact_details_screen.dart';
import '../../screens/endorsements/change_general_info_screen.dart';
import '../../screens/endorsements/motor_cancellation_screen.dart';
import '../../screens/endorsements/medmal_cancellation_screen.dart';
import '../../screens/endorsements/travel_cancellation_screen.dart';
import '../../screens/endorsements/update_sequence_screen.dart';
import '../../screens/endorsements/driver_addition_screen.dart';
import '../../screens/endorsements/member_addition_screen.dart';
import '../../screens/endorsements/member_addition_quotation_screen.dart';
import '../../screens/endorsements/member_info_change_screen.dart';
import '../../screens/endorsements/member_deletion_screen.dart';
import '../../screens/endorsements/medical_endorsement_member_details_screen.dart';
import '../../screens/endorsements/medical_requests_list_screen.dart';
import '../../screens/claims_screen.dart';
import '../../screens/claims/register_claim_screen.dart';
import '../../screens/claims/claim_status_screen.dart';
import '../../screens/claims/claim_status_search_screen.dart';
import '../../screens/claims/upload_documents_screen.dart';
import '../../screens/claims/medical_claim_selection_screen.dart';
import '../../screens/claims/travel_claim_selection_screen.dart';
import '../../screens/claims/travel_claim_registration_screen.dart';
import '../../screens/claims/medmal_claim_selection_screen.dart';
import '../../screens/claims/medmal_claim_registration_screen.dart';
import '../../screens/claims/general_claim_details_screen.dart';
import '../../screens/claims/medical_reimbursement_claim_screen.dart';
import '../../screens/claims/medical_patient_details_screen.dart';
import '../../screens/claims/medical_general_info_screen.dart';
import '../../screens/claims/medical_payment_details_screen.dart';
import '../../screens/claims/reimbursement_details_screen.dart';
import '../../screens/dynamic_page_screen.dart';
import '../../screens/admin/admin_footer_screen.dart';
import '../../screens/admin/admin_pages_screen.dart';
import '../../screens/admin/admin_banner_screen.dart';
import '../../screens/admin/admin_payment_config_screen.dart';
import '../../screens/admin/admin_api_config_screen.dart';
import '../../screens/admin/admin_contact_screen.dart';
import '../../screens/admin/admin_article_screen.dart';
import '../../screens/article_detail_screen.dart';
import '../../screens/medical/medical_sponsor_details_screen.dart';
import '../../screens/medical/medical_sponsor_details_new_screen.dart';
import '../../screens/medical/medical_company_details_screen.dart';
import '../../screens/medical/medical_member_details_screen.dart';
import '../../screens/medical/medical_health_declaration_screen.dart';
import '../../screens/medical/medical_quotation_screen.dart';
import '../../screens/medical/medical_kyc_screen.dart';
import '../../screens/medical/medical_aml_questions_screen.dart';
import '../../screens/medical/medical_hdf_questions_screen.dart';
import '../../screens/payment/payment_screen.dart';
import '../../screens/payment/payment_failed_screen.dart';
import '../../screens/payment/payment_success_screen.dart';
import '../../screens/domestic_helper/domestic_helper_details_screen.dart';
import '../../screens/domestic_helper/domestic_helper_coverages_screen.dart';
import '../../screens/domestic_helper/domestic_helper_premium_screen.dart';
import '../../screens/domestic_helper/domestic_helper_payment_screen.dart';
import '../../screens/policy_wording/policy_wording_screen.dart';
import '../../screens/complaint_screen.dart';
class AppRouter {
  static final GoRouter _router = GoRouter(
    initialLocation: '/dashboard',
    redirect: (context, state) {
      final currentLocation = state.uri.path;
      if (currentLocation.startsWith('/admin')) {
        final adminAuthProvider = Provider.of<AdminAuthProvider>(
          context,
          listen: false,
        );
        final isAdminLoggedIn = adminAuthProvider.isAdminLoggedIn;
        if (currentLocation == '/admin') {
          if (isAdminLoggedIn) {
            return '/admin/dashboard';
          } else {
            return '/admin/login';
          }
        }
        if (currentLocation == '/admin/login') {
          if (isAdminLoggedIn) {
            return '/admin/dashboard';
          }
          return null;
        }
        if (currentLocation != '/admin/login' && !isAdminLoggedIn) {
          return '/admin/login';
        }
        return null;
      }
      if (currentLocation == '/') {
        return '/dashboard';
      }
      final isPublicPage = currentLocation.startsWith('/pages/');
      if (isPublicPage) {
        return null;
      }
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final isLoggedIn = authProvider.isLoggedIn;
      final isPublicRoute =
          currentLocation == '/dashboard' ||
          currentLocation == '/login' ||
          currentLocation == '/registration' ||
          currentLocation == '/otp' ||
          currentLocation ==
              '/medmal-premium';
      if (isLoggedIn &&
          (currentLocation == '/login' ||
              currentLocation == '/registration' ||
              currentLocation == '/otp')) {
        final intendedDestination = StorageService.getIntendedDestination();
        if (intendedDestination != null) {
          StorageService.clearIntendedDestination();
          return intendedDestination;
        }
        return '/dashboard';
      }
      if (!isLoggedIn && !isPublicRoute) {
        StorageService.saveIntendedDestination(currentLocation);
        return '/login';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', redirect: (context, state) => '/dashboard'),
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
        path: '/uploads-information',
        name: 'uploads-information',
        builder: (context, state) => const UploadsInformationScreen(),
      ),
      GoRoute(
        path: '/requirements-confirmed',
        name: 'requirements-confirmed',
        builder: (context, state) => const RequirementsConfirmedScreen(),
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
        path: '/travel',
        name: 'travel',
        builder: (context, state) => const TravelFormScreen(),
      ),
      GoRoute(
        path: '/travel-premium',
        name: 'travel-premium',
        builder: (context, state) => const TravelPremiumScreen(),
      ),
      GoRoute(
        path: '/travel-member-details',
        name: 'travel-member-details',
        builder: (context, state) => const TravelMemberDetailsScreen(),
      ),
      GoRoute(
        path: '/travel-personal-details',
        name: 'travel-personal-details',
        builder: (context, state) => const TravelPersonalDetailsScreen(),
      ),
      GoRoute(
        path: '/travel-contact-details',
        name: 'travel-contact-details',
        builder: (context, state) => const TravelContactDetailsScreen(),
      ),
      GoRoute(
        path: '/domestic-helper',
        name: 'domestic-helper',
        builder: (context, state) => const DomesticHelperDetailsScreen(),
      ),
      GoRoute(
        path: '/domestic-helper-coverages',
        name: 'domestic-helper-coverages',
        builder: (context, state) => const DomesticHelperCoveragesScreen(),
      ),
      GoRoute(
        path: '/domestic-helper-premium',
        name: 'domestic-helper-premium',
        builder: (context, state) => const DomesticHelperPremiumScreen(),
      ),
      GoRoute(
        path: '/domestic-helper-payment',
        name: 'domestic-helper-payment',
        builder: (context, state) => const DomesticHelperPaymentScreen(),
      ),
      GoRoute(
        path: '/policy-wording',
        name: 'policy-wording',
        builder: (context, state) => const PolicyWordingScreen(),
      ),
      GoRoute(
        path: '/complaint',
        name: 'complaint',
        builder: (context, state) => const ComplaintScreen(),
      ),
      GoRoute(
        path: '/feedback',
        name: 'feedback',
        builder: (context, state) => const FeedbackScreen(),
      ),
      GoRoute(
        path: '/payment',
        name: 'payment',
        builder: (context, state) => const PaymentScreen(),
      ),
      GoRoute(
        path: '/payment-failed',
        name: 'payment-failed',
        builder: (context, state) {
          final formData = state.extra as Map<String, dynamic>?;
          return PaymentFailedScreen(formData: formData);
        },
      ),
      GoRoute(
        path: '/payment-success',
        name: 'payment-success',
        builder: (context, state) {
          final paymentData = state.extra as Map<String, dynamic>?;
          return PaymentSuccessScreen(paymentData: paymentData);
        },
      ),
      GoRoute(
        path: '/medical',
        name: 'medical',
        builder: (context, state) => const MedicalSponsorDetailsScreen(),
      ),
      GoRoute(
        path: '/medical-sponsor-details',
        name: 'medical-sponsor-details',
        builder: (context, state) => const MedicalSponsorDetailsNewScreen(),
      ),
      GoRoute(
        path: '/medical-company-details',
        name: 'medical-company-details',
        builder: (context, state) => const MedicalCompanyDetailsScreen(),
      ),
      GoRoute(
        path: '/medical-member-details',
        name: 'medical-member-details',
        builder: (context, state) => const MedicalMemberDetailsScreen(),
      ),
      GoRoute(
        path: '/medical-health-declaration',
        name: 'medical-health-declaration',
        builder: (context, state) {
          final policyNo = state.uri.queryParameters['policyNo'];
          final endorsementNo = state.uri.queryParameters['endorsementNo'];
          final isEndorsement = state.uri.queryParameters['isEndorsement'] == 'true';
          return MedicalHealthDeclarationScreen(
            policyNo: policyNo,
            endorsementNo: endorsementNo,
            isEndorsement: isEndorsement,
          );
        },
      ),
      GoRoute(
        path: '/medical-quotation',
        name: 'medical-quotation',
        builder: (context, state) => const MedicalQuotationScreen(),
      ),
      GoRoute(
        path: '/medical-kyc',
        name: 'medical-kyc',
        builder: (context, state) => const MedicalKycScreen(),
      ),
      GoRoute(
        path: '/medical-aml-questions',
        name: 'medical-aml-questions',
        builder: (context, state) => const MedicalAmlQuestionsScreen(),
      ),
      GoRoute(
        path: '/medical-hdf-questions',
        name: 'medical-hdf-questions',
        builder: (context, state) => const MedicalHdfQuestionsScreen(),
      ),
      GoRoute(
        path: '/endorsements/change-general-info',
        name: 'change-general-info',
        builder: (context, state) {
          final policyNo = state.uri.queryParameters['policyNo'];
          return ChangeGeneralInfoScreen(policyNo: policyNo);
        },
      ),
      GoRoute(
        path: '/endorsements/motor-cancellation',
        name: 'motor-cancellation',
        builder: (context, state) {
          final policyNo = state.uri.queryParameters['policyNo'];
          return MotorCancellationScreen(policyNo: policyNo);
        },
      ),
      GoRoute(
        path: '/endorsements/medmal-cancellation',
        name: 'medmal-cancellation',
        builder: (context, state) {
          final policyNo = state.uri.queryParameters['policyNo'];
          return MedmalCancellationScreen(policyNo: policyNo);
        },
      ),
      GoRoute(
        path: '/endorsements/travel-cancellation',
        name: 'travel-cancellation',
        builder: (context, state) {
          final policyNo = state.uri.queryParameters['policyNo'];
          return TravelCancellationScreen(policyNo: policyNo);
        },
      ),
      GoRoute(
        path: '/endorsements/travel-change-general-info',
        name: 'travel-change-general-info',
        builder: (context, state) {
          final policyNo = state.uri.queryParameters['policyNo'];
          return ChangeGeneralInfoScreen(policyNo: policyNo);
        },
      ),
      GoRoute(
        path: '/endorsements/update-sequence',
        name: 'update-sequence',
        builder: (context, state) {
          final policyNo = state.uri.queryParameters['policyNo'];
          return UpdateSequenceScreen(policyNo: policyNo);
        },
      ),
      GoRoute(
        path: '/endorsements/driver-addition',
        name: 'driver-addition',
        builder: (context, state) {
          final policyNo = state.uri.queryParameters['policyNo'];
          return DriverAdditionScreen(policyNo: policyNo);
        },
      ),
      GoRoute(
        path: '/endorsements/member-addition',
        name: 'member-addition',
        builder: (context, state) {
          final policyNo = state.uri.queryParameters['policyNo'];
          final endorsementNo = state.uri.queryParameters['endorsementNo'];
          final editMode =
              state.uri.queryParameters['editMode'] == 'true' ? true : false;
          final uwStatus = state.uri.queryParameters['uwStatus'];
          final isNewFlow = state.uri.queryParameters['isNewFlow'] == 'true';
          return MemberAdditionScreen(
            policyNo: policyNo,
            endorsementNo: endorsementNo,
            isEditMode: editMode,
            uwStatus: uwStatus,
            isNewFlow: isNewFlow,
          );
        },
      ),
      GoRoute(
        path: '/endorsements/member-addition-quotation',
        name: 'member-addition-quotation',
        builder: (context, state) {
          return const MemberAdditionQuotationScreen();
        },
      ),
      GoRoute(
        path: '/endorsements/member-info-change',
        name: 'member-info-change',
        builder: (context, state) {
          final regNo = state.uri.queryParameters['regNo'];
          final policyNo = state.uri.queryParameters['policyNo'];
          final endorsementNo = state.uri.queryParameters['endorsementNo'];
          final uwStatus = state.uri.queryParameters['uwStatus'];
          final isNewFlow = state.uri.queryParameters['isNewFlow'] == 'true';
          return MemberInfoChangeScreen(
            regNo: regNo,
            policyNo: policyNo,
            endorsementNo: endorsementNo,
            uwStatus: uwStatus,
            isNewFlow: isNewFlow,
          );
        },
      ),
      GoRoute(
        path: '/endorsements/member-deletion',
        name: 'member-deletion',
        builder: (context, state) {
          final policyNo = state.uri.queryParameters['policyNo'];
          final endorsementNo = state.uri.queryParameters['endorsementNo'];
          final isNewFlow = state.uri.queryParameters['isNewFlow'] == 'true';
          return MemberDeletionScreen(
            policyNo: policyNo,
            endorsementNo: endorsementNo,
            isNewFlow: isNewFlow,
          );
        },
      ),
      GoRoute(
        path: '/endorsements/medical-member-details',
        name: 'endorsement-medical-member-details',
        builder: (context, state) {
          return const MedicalEndorsementMemberDetailsScreen();
        },
      ),
      GoRoute(
        path: '/endorsements/medical-requests',
        name: 'medical-requests',
        builder: (context, state) {
          final policyNo = state.uri.queryParameters['policyNo'];
          return MedicalRequestsListScreen(policyNo: policyNo);
        },
      ),
      GoRoute(
        path: '/claims',
        name: 'claims',
        builder: (context, state) => const ClaimsScreen(),
      ),
      GoRoute(
        path: '/claims/register',
        name: 'register-claim',
        builder: (context, state) => const RegisterClaimScreen(),
      ),
      GoRoute(
        path: '/claims/search-status',
        name: 'claim-status-search',
        builder: (context, state) => const ClaimStatusSearchScreen(),
      ),
      GoRoute(
        path: '/claims/status/:claimRef',
        name: 'claim-status',
        builder: (context, state) {
          final claimRef = state.pathParameters['claimRef'] ?? '';
          return ClaimStatusScreen(claimRef: claimRef);
        },
      ),
      GoRoute(
        path: '/claims/upload/:claimRef',
        name: 'upload-documents',
        builder: (context, state) {
          final claimRef = state.pathParameters['claimRef'] ?? '';
          return UploadDocumentsScreen(claimRef: claimRef);
        },
      ),
      GoRoute(
        path: '/claims/medical/selection',
        name: 'medical-claim-selection',
        builder: (context, state) => const MedicalClaimSelectionScreen(),
      ),
      GoRoute(
        path: '/claims/medical/reimbursement',
        name: 'medical-reimbursement-claim',
        builder: (context, state) => const MedicalReimbursementClaimScreen(),
      ),
      GoRoute(
        path: '/claims/medical/patient-details',
        name: 'medical-patient-details',
        builder: (context, state) {
          final formData = state.extra as Map<String, dynamic>?;
          return MedicalPatientDetailsScreen(formData: formData);
        },
      ),
      GoRoute(
        path: '/claims/medical/general-info',
        name: 'medical-general-info',
        builder: (context, state) {
          final formData = state.extra as Map<String, dynamic>?;
          return MedicalGeneralInfoScreen(formData: formData);
        },
      ),
      GoRoute(
        path: '/claims/medical/payment-details',
        name: 'medical-payment-details',
        builder: (context, state) {
          final formData = state.extra as Map<String, dynamic>?;
          return MedicalPaymentDetailsScreen(formData: formData);
        },
      ),
      GoRoute(
        path: '/claims/reimbursement/:reimNumber',
        name: 'reimbursement-details',
        builder: (context, state) {
          final reimNumber = state.pathParameters['reimNumber'] ?? '';
          return ReimbursementDetailsScreen(reimNumber: reimNumber);
        },
      ),
      GoRoute(
        path: '/claims/travel/selection',
        name: 'travel-claim-selection',
        builder: (context, state) => const TravelClaimSelectionScreen(),
      ),
      GoRoute(
        path: '/claims/travel/register',
        name: 'travel-claim-register',
        builder: (context, state) => const TravelClaimRegistrationScreen(),
      ),
      GoRoute(
        path: '/claims/medmal/selection',
        name: 'medmal-claim-selection',
        builder: (context, state) => const MedmalClaimSelectionScreen(),
      ),
      GoRoute(
        path: '/claims/medmal/register',
        name: 'medmal-claim-register',
        builder: (context, state) => const MedmalClaimRegistrationScreen(),
      ),
      GoRoute(
        path: '/claims/general/:claimNo',
        name: 'general-claim-details',
        builder: (context, state) {
          final claimNo = state.pathParameters['claimNo'] ?? '';
          return GeneralClaimDetailsScreen(claimNo: claimNo);
        },
      ),
      GoRoute(
        path: '/nav-test',
        name: 'nav-test',
        builder: (context, state) => const NavigationTestWidget(),
      ),
      GoRoute(
        path: '/admin',
        name: 'admin',
        redirect: (context, state) {
          final adminAuthProvider = Provider.of<AdminAuthProvider>(
            context,
            listen: false,
          );
          if (adminAuthProvider.isAdminLoggedIn) {
            return '/admin/dashboard';
          } else {
            return '/admin/login';
          }
        },
      ),
      GoRoute(
        path: '/admin/login',
        name: 'admin-login',
        builder: (context, state) => const AdminLoginScreen(),
      ),
      GoRoute(
        path: '/admin/dashboard',
        name: 'admin-dashboard',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/hero-section',
        name: 'admin-hero-section',
        builder: (context, state) => const AdminHeroSectionScreen(),
      ),
      GoRoute(
        path: '/admin/app-branding',
        name: 'admin-app-branding',
        builder: (context, state) => const AdminAppBrandingScreen(),
      ),
      GoRoute(
        path: '/admin/footer',
        name: 'admin-footer',
        builder: (context, state) => const AdminFooterScreen(),
      ),
      GoRoute(
        path: '/admin/banners',
        name: 'admin-banners',
        builder: (context, state) => const AdminBannerScreen(),
      ),
      GoRoute(
        path: '/admin/home-icons',
        name: 'admin-home-icons',
        builder: (context, state) => const AdminHomeIconsScreen(),
      ),
      GoRoute(
        path: '/admin/pages',
        name: 'admin-pages',
        builder: (context, state) => const AdminPagesScreen(),
      ),
      GoRoute(
        path: '/admin/payment-config',
        name: 'admin-payment-config',
        builder: (context, state) => const AdminPaymentConfigScreen(),
      ),
      GoRoute(
        path: '/admin/api-config',
        name: 'admin-api-config',
        builder: (context, state) => const AdminApiConfigScreen(),
      ),
      GoRoute(
        path: '/admin/contacts',
        name: 'admin-contacts',
        builder: (context, state) => const AdminContactScreen(),
      ),
      GoRoute(
        path: '/admin/articles',
        name: 'admin-articles',
        builder: (context, state) => const AdminArticleScreen(),
      ),
      GoRoute(
        path: '/articles/:id',
        name: 'article-detail',
        builder: (context, state) {
          final id = state.pathParameters['id'] ?? '';
          return ArticleDetailScreen(articleId: id);
        },
      ),
      GoRoute(
        path: '/pages/:slug',
        name: 'dynamic-page',
        builder: (context, state) {
          final slug = state.pathParameters['slug'] ?? '';
          return DynamicPageScreen(slug: slug);
        },
      ),
    ],
    errorBuilder: (context, state) {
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
                child: Text('Go to Dashboard'.tr()),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.go('/'),
                child: Text('Go Home'.tr()),
              ),
            ],
          ),
        ),
      );
    },
  );
  static GoRouter get router => _router;
}