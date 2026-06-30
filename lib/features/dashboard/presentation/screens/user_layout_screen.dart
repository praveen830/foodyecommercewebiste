import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'user_home_screen.dart';
import 'profile_screen.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class UserLayoutScreen extends ConsumerStatefulWidget {
  const UserLayoutScreen({super.key});

  @override
  ConsumerState<UserLayoutScreen> createState() => _UserLayoutScreenState();
}

class _UserLayoutScreenState extends ConsumerState<UserLayoutScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).value;
    final isLoggedIn = user != null;

    final List<Widget> screens = [
      const UserHomeScreen(),
      const CartScreen(),
      if (isLoggedIn) const ProfileScreen(),
    ];

    if (_currentIndex >= screens.length) {
      _currentIndex = 0;
    }

    final bottomNavItems = [
      const BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        activeIcon: Icon(Icons.home),
        label: 'Home',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.shopping_cart_outlined),
        activeIcon: Icon(Icons.shopping_cart),
        label: 'Cart',
      ),
      if (isLoggedIn)
        const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profile',
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Foody', style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _currentIndex = 0),
            icon: Icon(Icons.home, color: _currentIndex == 0 ? Colors.deepOrange : Colors.grey),
            label: Text('Home', style: TextStyle(color: _currentIndex == 0 ? Colors.deepOrange : Colors.grey)),
          ),
          TextButton.icon(
            onPressed: () => setState(() => _currentIndex = 1),
            icon: Icon(Icons.shopping_cart, color: _currentIndex == 1 ? Colors.deepOrange : Colors.grey),
            label: Text('Cart', style: TextStyle(color: _currentIndex == 1 ? Colors.deepOrange : Colors.grey)),
          ),
          if (!isLoggedIn) ...[
            TextButton(
              onPressed: () => context.push('/login?next=/home'),
              child: const Text('Login', style: TextStyle(color: Colors.black)),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 16.0, left: 8.0, top: 10, bottom: 10),
              child: ElevatedButton(
                onPressed: () => context.push('/register?next=/home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text('Sign Up'),
              ),
            ),
          ] else ...[
            TextButton.icon(
              onPressed: () => setState(() => _currentIndex = 2),
              icon: Icon(Icons.person, color: _currentIndex == 2 ? Colors.deepOrange : Colors.grey),
              label: Text('Profile', style: TextStyle(color: _currentIndex == 2 ? Colors.deepOrange : Colors.grey)),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 16.0, left: 8.0),
              child: TextButton.icon(
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Logout', style: TextStyle(color: Colors.red)),
              ),
            ),
          ],
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: MediaQuery.of(context).size.width < 600 ? Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          selectedItemColor: Colors.deepOrange,
          unselectedItemColor: Colors.grey,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          backgroundColor: Colors.white,
          elevation: 0,
          items: bottomNavItems,
        ),
      ) : null,
    );
  }
}
