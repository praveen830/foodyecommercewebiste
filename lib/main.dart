import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'config/api_config.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/routing/app_router.dart';

import 'package:flutter/foundation.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError();
});

void main() async {
  // Capture all unhandled errors in Flutter
  FlutterError.onError = (FlutterErrorDetails details) {
    debugPrint("=== FLUTTER ERROR CAUGHT ===");
    debugPrint(details.exceptionAsString());
    debugPrint(details.stack.toString());
  };

  WidgetsFlutterBinding.ensureInitialized();
  
  // Capture all unhandled asynchronous errors
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint("=== ASYNC ERROR CAUGHT ===");
    debugPrint(error.toString());
    debugPrint(stack.toString());
    return true;
  };
  
  final prefs = await SharedPreferences.getInstance();
  
  // Set to false so the user can see the splash screen again
  await prefs.setBool('hasSeenSplash', false);
  
  try {
    await dotenv.load(fileName: "config.env");
  } catch (e) {
    debugPrint("Failed to load config.env file or mapbox token: $e");
  }

  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyCG-9i-5YyXk2Dag0ow9XMVbcgyBuXNPP0",
        authDomain: "foodymelo.firebaseapp.com",
        databaseURL: "https://foodymelo-default-rtdb.firebaseio.com",
        projectId: "foodymelo",
        storageBucket: "foodymelo.firebasestorage.app",
        messagingSenderId: "976254096",
        appId: "1:976254096:web:e4992123789e25ce899415",
      ),
    );
  } catch (e) {
    debugPrint("Firebase init error: $e");
  }

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const MyApp(),
    )
  );
}

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      scaffoldMessengerKey: scaffoldMessengerKey,
      title: 'Foody',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ref.watch(themeModeProvider),
      routerConfig: router,
    );
  }
}
