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
import '../../features/auth/presentation/screens/role_guard_screen.dart';
import '../../features/auth/presentation/screens/admin_login_screen.dart';
import '../../features/dashboard/presentation/screens/user_layout_screen.dart';
import '../../features/admin/presentation/screens/admin_layout_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/addresses_screen.dart';
import '../../features/profile/presentation/screens/favorites_screen.dart';
import '../../features/profile/presentation/screens/order_history_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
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
        builder: (context, state) => LoginScreen(nextRoute: state.uri.queryParameters['next']),
      ),
      GoRoute(
        path: '/admin-login',
        builder: (context, state) => const AdminLoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => RegisterScreen(nextRoute: state.uri.queryParameters['next']),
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
        path: '/role-guard',
        builder: (context, state) => const RoleGuardScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const UserLayoutScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminLayoutScreen(),
      ),
      GoRoute(
        path: '/profile/edit',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/profile/addresses',
        builder: (context, state) => const AddressesScreen(),
      ),
      GoRoute(
        path: '/profile/favorites',
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        path: '/profile/orders',
        builder: (context, state) => const OrderHistoryScreen(),
      ),
      GoRoute(
        path: '/profile/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    redirect: (context, state) {
      final user = ref.read(authStateProvider).value;
      final isLoading = ref.read(authStateProvider).isLoading;
      
      if (isLoading) return null;

      final isSplashOrAnim = state.uri.path == '/splash' || state.uri.path == '/animation';
      if (isSplashOrAnim) return null;

      final isAuthRoute = state.uri.path == '/login' || state.uri.path == '/admin-login' || state.uri.path == '/register' || state.uri.path == '/forgot-password';

      // Define routes that require authentication
      final isProtectedRoute = state.uri.path.startsWith('/profile') || state.uri.path.startsWith('/admin') && state.uri.path != '/admin-login';

      if (user == null) {
        if (isProtectedRoute) {
          return '/login?next=${state.uri.path}';
        }
        return null; // Guests can access /home, /cart, etc.
      }

      if (isAuthRoute || state.uri.path == '/verify-email') {
        return '/role-guard';
      }

      return null;
    },
  );
});
