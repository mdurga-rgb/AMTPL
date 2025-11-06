import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'core/providers/language_provider.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/admin_auth_provider.dart';
import 'core/providers/admin_panel_provider.dart';
import 'core/providers/hero_slideshow_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/providers/branding_provider.dart';
import 'core/providers/policies_provider.dart';
import 'core/providers/motor_quote_provider.dart';
import 'core/providers/motor_details_provider.dart';
import 'core/providers/motor_premium_provider.dart';
import 'core/providers/motor_insurance_provider.dart';
import 'core/providers/quotes_provider.dart';
import 'core/services/getddlmotor_data_service.dart';
import 'core/providers/medmal_provider.dart';
import 'core/providers/travel_provider.dart';
import 'core/providers/endorsements_provider.dart';
import 'core/services/storage_service.dart';
import 'core/services/api_service.dart';
import 'core/services/hive_service.dart';
import 'core/router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize services
  await StorageService.init();
  await ApiService().init();
  await HiveService.init();

  // Preload motor insurance dropdown data in background
  GetDDLMotorDataService.instance.preloadData();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AdminAuthProvider()),
        ChangeNotifierProvider(create: (_) => AdminPanelProvider()),
        ChangeNotifierProvider(create: (_) => HeroSlideshowProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => BrandingProvider()),
        ChangeNotifierProvider(create: (_) => PoliciesProvider()),
        ChangeNotifierProvider(create: (_) => MotorQuoteProvider()),
        ChangeNotifierProvider(create: (_) => MotorDetailsProvider()),
        ChangeNotifierProvider(create: (_) => MotorPremiumProvider()),
        ChangeNotifierProvider(create: (_) => MotorInsuranceProvider()),
        ChangeNotifierProvider(create: (_) => QuotesProvider()),
        ChangeNotifierProvider(create: (_) => MedmalProvider()),
        ChangeNotifierProvider(create: (_) => TravelProvider()),
        ChangeNotifierProvider(create: (_) => EndorsementsProvider()),
      ],
      child: Consumer3<LanguageProvider, AuthProvider, ThemeProvider>(
        builder: (
          context,
          languageProvider,
          authProvider,
          themeProvider,
          child,
        ) {
          return MaterialApp.router(
            title: 'AMTPL',
            debugShowCheckedModeBanner: false,

            // Router
            routerConfig: AppRouter.router,

            // Localization
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', ''), // English
              Locale('ar', ''), // Arabic
            ],
            locale: languageProvider.locale,

            // Theme
            theme: themeProvider.lightTheme,

            // Error handling
            builder: (context, child) {
              return Directionality(
                textDirection: languageProvider.textDirection,
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}
