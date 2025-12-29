import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'package:flutter/foundation.dart' as foundation;
import 'package:go_router/go_router.dart';
import 'firebase_options.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';
import 'widgets/webview_web_stub.dart'
    if (dart.library.html) 'package:webview_flutter_web/webview_flutter_web.dart'
    as webview_web;
import 'core/providers/language_provider.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/admin_auth_provider.dart';
import 'core/providers/admin_hero_section_provider.dart';
import 'core/providers/admin_home_icons_provider.dart';
import 'core/providers/home_icons_provider.dart';
import 'core/providers/policy_wording_provider.dart';
import 'core/providers/hero_slideshow_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/providers/branding_provider.dart';
import 'core/providers/policies_provider.dart';
import 'core/providers/motor_quote_provider.dart';
import 'core/providers/motor_details_provider.dart';
import 'core/providers/motor_premium_provider.dart';
import 'core/providers/motor_insurance_provider.dart';
import 'core/providers/quotes_provider.dart';
import 'core/providers/medmal_provider.dart';
import 'core/providers/travel_provider.dart';
import 'core/providers/endorsements_provider.dart';
import 'core/providers/member_info_change_provider.dart';
import 'core/providers/claims_provider.dart';
import 'core/providers/medical_provider.dart';
import 'core/providers/proposals_provider.dart';
import 'core/providers/domestic_helper_provider.dart';
import 'core/providers/footer_provider.dart';
import 'core/providers/admin_footer_provider.dart';
import 'core/providers/page_provider.dart';
import 'core/providers/admin_page_provider.dart';
import 'core/providers/banner_provider.dart';
import 'core/providers/admin_banner_provider.dart';
import 'core/providers/article_provider.dart';
import 'core/providers/admin_article_provider.dart';
import 'core/providers/admin_payment_config_provider.dart';
import 'core/providers/admin_api_config_provider.dart';
import 'core/providers/admin_contact_provider.dart';
import 'core/providers/contact_provider.dart';
import 'core/services/storage_service.dart';
import 'core/services/api_service.dart';
import 'core/services/hive_service.dart';
import 'core/services/fcm_service.dart';
import 'core/services/image_cache_service.dart';
import 'core/services/config_service.dart';
import 'core/router/app_router.dart';
import 'core/utils/app_logger.dart';
import 'core/utils/print_interceptor.dart';
import 'core/utils/device_security_check.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final originalDebugPrint = foundation.debugPrint;
  foundation.debugPrint = (String? message, {int? wrapWidth}) {
    if (AppLogger.enableDebugLogging) {
      originalDebugPrint(message, wrapWidth: wrapWidth);
    }
  };
  AppLogger.init();
  AppLogger.enableDebugLogging = kDebugMode;
  PrintInterceptor.init();
  PrintInterceptor.updateFlag();
  if (kIsWeb) {
    GoRouter.optionURLReflectsImperativeAPIs = true;
    _registerWebViewForWeb();
    _setupWebErrorHandling();
  }
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (e, stackTrace) {
    AppLogger.e('Failed to initialize Firebase', e, stackTrace);
  }
  try {
    final isCompromised = await DeviceSecurityCheck.checkDeviceSecurity();
    if (isCompromised) {
      AppLogger.w('Security Warning: Device appears to be rooted/jailbroken');
    }
  } catch (e) {
    AppLogger.w('Device security check failed', e);
  }
  await StorageService.init();
  await HiveService.init();
  EasyLocalization.logger.enableBuildModes = [];
  await EasyLocalization.ensureInitialized();
  runApp(const MyApp());
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Future<void> initializeServices() async {
      try {
        await ConfigService().initialize();
      } catch (e, stackTrace) {
        AppLogger.w('Failed to initialize Config Service', e);
        AppLogger.w('Config Service error stack', stackTrace);
      }
      try {
        await ApiService().init();
      } catch (e, stackTrace) {
        AppLogger.w('Failed to initialize API Service', e);
        AppLogger.w('API Service error stack', stackTrace);
      }
      try {
        final context = WidgetsBinding.instance.rootElement;
        if (context != null) {
          final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
          await languageProvider.init();
        }
      } catch (e, stackTrace) {
        AppLogger.w('Failed to complete LanguageProvider initialization', e);
        AppLogger.w('LanguageProvider error stack', stackTrace);
      }
      try {
        ImageCacheService.initialize();
      } catch (e, stackTrace) {
        AppLogger.w('Failed to initialize Image Cache Service', e);
        AppLogger.w('ImageCacheService error stack', stackTrace);
      }
      try {
        await FCMService().initialize();
      } catch (e, stackTrace) {
        AppLogger.w('Failed to initialize FCM Service', e);
        AppLogger.w('FCM Service error stack', stackTrace);
      }
    }
    initializeServices().catchError((error, stackTrace) {
      AppLogger.e('Unhandled error in service initialization', error, stackTrace);
    });
  });
}
void _registerWebViewForWeb() {
  if (!kIsWeb) return;
  try {
    if (kIsWeb) {
      WebViewPlatform.instance = webview_web.WebWebViewPlatform();
    }
  } catch (e) {
    AppLogger.w('Failed to register WebView web implementation', e);
  }
}
void _setupWebErrorHandling() {
  if (!kIsWeb) return;
  try {
    if (foundation.kIsWeb) {
    }
  } catch (e) {
    AppLogger.w('Failed to setup web error handling', e);
  }
  FlutterError.onError = (FlutterErrorDetails details) {
    AppLogger.e(
      'Flutter Error: ${details.exception}',
      details.exception,
      details.stack,
    );
    if (foundation.kDebugMode) {
      FlutterError.presentError(details);
    }
  };
}
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) {
            final provider = LanguageProvider();
            provider.loadSavedLanguageSync();
            return provider;
          },
        ),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => BrandingProvider()),
        ChangeNotifierProvider(create: (_) => PoliciesProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => MotorQuoteProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => MotorDetailsProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => MotorPremiumProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => MotorInsuranceProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => QuotesProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => ProposalsProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => MedmalProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => TravelProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => EndorsementsProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => MemberInfoChangeProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => ClaimsProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => MedicalProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => DomesticHelperProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => PageProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => HomeIconsProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => PolicyWordingProvider(), lazy: true),
        ChangeNotifierProvider(
          create: (_) => HeroSlideshowProvider(),
          lazy: true,
        ),
        ChangeNotifierProvider(create: (_) => FooterProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => BannerProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => ArticleProvider(), lazy: true),
        ChangeNotifierProvider(create: (_) => AdminAuthProvider(), lazy: true),
        ChangeNotifierProvider(
          create: (_) => AdminHeroSectionProvider(),
          lazy: true,
        ),
        ChangeNotifierProvider(
          create: (_) => AdminHomeIconsProvider(),
          lazy: true,
        ),
        ChangeNotifierProvider(
          create: (_) => AdminFooterProvider(),
          lazy: true,
        ),
        ChangeNotifierProvider(create: (_) => AdminPageProvider(), lazy: true),
        ChangeNotifierProvider(
          create: (_) => AdminBannerProvider(),
          lazy: true,
        ),
        ChangeNotifierProvider(
          create: (_) => AdminArticleProvider(),
          lazy: true,
        ),
        ChangeNotifierProvider(
          create: (_) => AdminPaymentConfigProvider(),
          lazy: true,
        ),
        ChangeNotifierProvider(
          create: (_) => AdminApiConfigProvider(),
          lazy: true,
        ),
        ChangeNotifierProvider(
          create: (_) => AdminContactProvider(),
          lazy: true,
        ),
        ChangeNotifierProvider(
          create: (_) => ContactProvider(),
          lazy: true,
        ),
      ],
      child: Consumer3<LanguageProvider, AuthProvider, ThemeProvider>(
        builder: (
          context,
          languageProvider,
          authProvider,
          themeProvider,
          child,
        ) {
          return EasyLocalization(
            supportedLocales: const [
              Locale('en'),
              Locale('ar'),
            ],
            path: 'assets/translations',
            fallbackLocale: const Locale('en'),
            startLocale: Locale(languageProvider.currentLanguage),
            child: Builder(
              builder: (easyLocalizationContext) {
                return MaterialApp.router(
                  title: 'AMTPL'.tr(),
                  debugShowCheckedModeBanner: false,
                  routerConfig: AppRouter.router,
                  localizationsDelegates: [
                    ...easyLocalizationContext.localizationDelegates,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  supportedLocales: easyLocalizationContext.supportedLocales,
                  locale: easyLocalizationContext.locale,
                  theme: themeProvider.lightTheme,
                  builder: (context, child) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      authProvider.setContext(context);
                      languageProvider.setContext(context);
                      if (languageProvider.isInitialized) {
                        final savedLocale = Locale(languageProvider.currentLanguage);
                        if (context.supportedLocales.contains(savedLocale)) {
                          context.setLocale(savedLocale);
                        }
                      }
                    });
                    return Directionality(
                      textDirection: languageProvider.textDirection,
                      child: child!,
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}