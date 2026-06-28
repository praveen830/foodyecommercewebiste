import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../screens/video_splash_screen.dart';
import '../../screens/animation_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/email_verification_screen.dart';
import '../../features/dashboard/presentation/screens/home_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';

// Helper to convert Firebase Auth stream to Listenable for GoRouter
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }
  late final _subscription;
  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(FirebaseAuth.instance.authStateChanges()),
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const VideoSplashScreen(),
      ),
      GoRoute(
        path: '/animation',
        builder: (context, state) => const AnimationScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/verify-email',
        builder: (context, state) => const EmailVerificationScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
    ],
    redirect: (context, state) {
      final user = ref.read(authStateProvider).value;
      final isLoading = ref.read(authStateProvider).isLoading;
      
      if (isLoading) return null;

      final isSplashOrAnim = state.uri.path == '/splash' || state.uri.path == '/animation';
      if (isSplashOrAnim) return null;

      final isAuthRoute = state.uri.path == '/login' || state.uri.path == '/register' || state.uri.path == '/forgot-password';

      if (user == null) {
        return isAuthRoute ? null : '/login';
      }

      // Temporarily bypass email verification during testing
      // if (!user.emailVerified) {
      //   return state.uri.path == '/verify-email' ? null : '/verify-email';
      // }

      if (isAuthRoute || state.uri.path == '/verify-email') {
        return '/home';
      }

      return null;
    },
  );
});
