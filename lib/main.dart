import 'dart:ui';
import 'package:flutter/material.dart';
//import 'screens/auth/login_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'firebase_options.dart';
import 'screens/auth/auth_gate.dart';
import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/garage_provider.dart';
import 'repositories/auth_repository.dart';

import 'repositories/cars_repository.dart';
import 'repositories/service_records_repository.dart';
import 'repositories/storage_repository.dart';

import 'core/config/app_config.dart';

Future<void> main() async{
  await SentryFlutter.init(
    (options) {
      options.dsn = 'https://b3823d9c88f190f338683f50e48b555b@o4512409438191616.ingest.de.sentry.io/4512409453658192';
      
      options.tracesSampleRate = 1.0;
    },
    appRunner: () async {
      WidgetsFlutterBinding.ensureInitialized();

      if (AppConfig.enableLogging) {
        debugPrint('=== GaragePro started in [${AppConfig.env.toUpperCase()}] mode ===');
      }

      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      await Supabase.initialize(
        url: 'https://qwvoxgmjlldwdmcsgjjt.supabase.co',
        publishableKey: 'sb_publishable_fvxs47RhMpub-A9Qt2j4lw_g2ah3Qfb',
      );

      runApp(
        MultiProvider(
          providers: [
            Provider<CarsRepository>(
              create: (_) => FirestoreCarsRepository(),
            ),
            Provider<ServiceRecordsRepository>(
              create: (_) => FirestoreServiceRecordsRepository(),
            ),
            Provider<StorageRepository>(
              create: (_) => SupabaseStorageRepository(),
            ),
            ChangeNotifierProvider<AppAuthProvider>(
              create: (context) => AppAuthProvider(
                AuthRepository(),
                storageRepo: context.read<StorageRepository>(),
              ),
            ),
            ChangeNotifierProxyProvider<AppAuthProvider, GarageProvider>(
              create: (context) => GarageProvider(
                carsRepository: context.read<CarsRepository>(),
                recordsRepository: context.read<ServiceRecordsRepository>(),
                storageRepository: context.read<StorageRepository>(),
              ),
              update: (context, auth, garage) {
                garage!.onAuthChanged(auth.currentUser?.uid);
                return garage;
              },
            ),
          ],
          child: const MyApp(),
        )
      );
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  static FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  static FirebaseAnalyticsObserver observer =
      FirebaseAnalyticsObserver(analytics: analytics);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: AppConfig.showDebugBanner,
      builder: (context, child) {
        return Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 390,
                maxHeight: 948,
              ),
              child: child,
            ),
          ),
        );
      },
      navigatorObservers: [observer],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueAccent,
          brightness: Brightness.light,
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}