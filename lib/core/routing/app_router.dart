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
import '../../features/auth/presentation/screens/admin_login_screen.dart';
import '../../features/dashboard/presentation/screens/user_layout_screen.dart';
import '../../features/dashboard/presentation/screens/products_screen.dart';
import '../../features/dashboard/presentation/screens/product_detail_screen.dart';
import '../../features/dashboard/presentation/screens/search_screen.dart';
import '../../features/dashboard/presentation/screens/categories_screen.dart';
import '../../features/admin/presentation/screens/admin_layout_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/addresses_screen.dart';
import '../../features/profile/presentation/screens/favorites_screen.dart';
import '../../features/profile/presentation/screens/order_history_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/cart/presentation/screens/checkout_screen.dart';
import '../../features/cart/presentation/screens/order_success_screen.dart';

import '../../main.dart'; // To access sharedPreferencesProvider

class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this.ref) {
    ref.listen(authStateProvider, (_, __) {
      Future.microtask(() => notifyListeners());
    });
    ref.listen(userModelProvider, (_, __) {
      Future.microtask(() => notifyListeners());
    });
  }
  final Ref ref;
}

final routerNotifierProvider = Provider<RouterNotifier>((ref) => RouterNotifier(ref));

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(routerNotifierProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  final hasSeenSplash = prefs.getBool('hasSeenSplash') ?? false;

  return GoRouter(
    initialLocation: hasSeenSplash ? '/home' : '/splash',
    refreshListenable: notifier,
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
        path: '/admin/login',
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
        path: '/home',
        builder: (context, state) => const UserLayoutScreen(),
      ),
      GoRoute(
        path: '/checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/order-success',
        builder: (context, state) => const OrderSuccessScreen(),
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/categories',
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: '/products',
        builder: (context, state) => ProductsScreen(
          categoryId: state.uri.queryParameters['categoryId'],
          categoryName: state.uri.queryParameters['categoryName'],
        ),
      ),
      GoRoute(
        path: '/product-detail/:id',
        builder: (context, state) => ProductDetailScreen(productId: state.pathParameters['id']!),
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
      final authState = ref.read(authStateProvider);
      final userModelAsync = ref.read(userModelProvider);
      
      if (authState.isLoading || userModelAsync.isLoading) return null;

      final user = authState.value;
      final userModel = userModelAsync.value;

      final isSplashOrAnim = state.uri.path == '/splash' || state.uri.path == '/animation';
      if (isSplashOrAnim) return null;

      final isAuthRoute = state.uri.path == '/login' || state.uri.path == '/admin/login' || state.uri.path == '/register' || state.uri.path == '/forgot-password';

      // Define routes that require authentication
      final isProtectedRoute = state.uri.path.startsWith('/profile') || state.uri.path.startsWith('/checkout') || (state.uri.path.startsWith('/admin') && state.uri.path != '/admin/login');

      if (user == null) {
        if (isProtectedRoute) {
          if (state.uri.path.startsWith('/admin')) {
            return '/admin/login';
          }
          return '/login?next=${state.uri.path}';
        }
        return null; // Guests can access /home, /cart, etc.
      }

      // Role Checks for Authenticated Users
      if (userModel != null) {
        final isAdmin = userModel.role == 'Admin';
        
        // Prevent Non-Admins from accessing /admin paths
        if (state.uri.path.startsWith('/admin') && state.uri.path != '/admin/login') {
          if (!isAdmin) {
            return '/home';
          }
        }

        // If they are on an Auth route but already logged in, send them to their dashboard
        if (isAuthRoute || state.uri.path == '/verify-email') {
          return isAdmin ? '/admin' : '/home';
        }
      }

      return null;
    },
  );
});
