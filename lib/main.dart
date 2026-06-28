import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'config/api_config.dart';
import 'core/theme/app_theme.dart';
import 'core/routing/app_router.dart';

import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'package:flutter/foundation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await dotenv.load(fileName: ".env");
    if (!kIsWeb) {
      MapboxOptions.setAccessToken(ApiConfig.mapboxAccessToken);
    }
  } catch (e) {
    debugPrint("Failed to load .env file or mapbox token: $e");
  }

  try {
    await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: ApiConfig.firebaseApiKey,
        authDomain: ApiConfig.firebaseAuthDomain,
        databaseURL: ApiConfig.firebaseDatabaseURL,
        projectId: ApiConfig.firebaseProjectId,
        storageBucket: ApiConfig.firebaseStorageBucket,
        messagingSenderId: ApiConfig.firebaseMessagingSenderId,
        appId: ApiConfig.firebaseAppId,
      ),
    );
  } catch (e) {
    debugPrint("Firebase init error: $e");
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Foody',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
