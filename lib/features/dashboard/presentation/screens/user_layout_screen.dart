import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'user_home_screen.dart';
import 'categories_screen.dart';
import 'profile_screen.dart';
import '../../../cart/presentation/screens/cart_screen.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';

class UserLayoutScreen extends ConsumerStatefulWidget {
  const UserLayoutScreen({super.key});

  @override
  ConsumerState<UserLayoutScreen> createState() => _UserLayoutScreenState();
}

class _UserLayoutScreenState extends ConsumerState<UserLayoutScreen> {

  @override
  Widget build(BuildContext context) {
    int currentIndex = ref.watch(dashboardTabProvider);
    final user = ref.watch(authStateProvider).value;
    final isLoggedIn = user != null;

    final List<Widget> screens = [
      const UserHomeScreen(),
      const CategoriesScreen(),
      const CartScreen(),
      if (isLoggedIn) const ProfileScreen(),
    ];

    if (currentIndex >= screens.length) {
      currentIndex = 0;
    }

    final bottomNavItems = [
      const BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        activeIcon: Icon(Icons.home),
        label: 'Home',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.grid_view_outlined),
        activeIcon: Icon(Icons.grid_view),
        label: 'Categories',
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

    final isWeb = MediaQuery.of(context).size.width >= 600;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const Text(
              'Foody',
              style: TextStyle(
                color: Colors.deepOrange,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: isWeb ? 500 : 250),
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey.shade900
                          : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search for restaurants, items or more',
                        hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                        prefixIcon: Icon(Icons.search, color: Colors.deepOrange, size: 18),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                      onChanged: (val) {
                        ref.read(searchQueryProvider.notifier).setQuery(val);
                        if (ref.read(dashboardTabProvider) != 0) {
                          ref.read(dashboardTabProvider.notifier).setIndex(0);
                        }
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        elevation: 0.5,
        actions: [
          if (isWeb) ...[
            TextButton.icon(
              onPressed: () => ref.read(dashboardTabProvider.notifier).setIndex(0),
              icon: Icon(Icons.home, color: currentIndex == 0 ? Colors.deepOrange : Colors.grey),
              label: Text('Home', style: TextStyle(color: currentIndex == 0 ? Colors.deepOrange : Colors.grey)),
            ),
            TextButton.icon(
              onPressed: () => ref.read(dashboardTabProvider.notifier).setIndex(1),
              icon: Icon(Icons.grid_view, color: currentIndex == 1 ? Colors.deepOrange : Colors.grey),
              label: Text('Categories', style: TextStyle(color: currentIndex == 1 ? Colors.deepOrange : Colors.grey)),
            ),
            TextButton.icon(
              onPressed: () => ref.read(dashboardTabProvider.notifier).setIndex(2),
              icon: Icon(Icons.shopping_cart, color: currentIndex == 2 ? Colors.deepOrange : Colors.grey),
              label: Text('Cart', style: TextStyle(color: currentIndex == 2 ? Colors.deepOrange : Colors.grey)),
            ),
          ] else ...[
            IconButton(
              icon: Icon(Icons.shopping_cart_outlined, color: currentIndex == 2 ? Colors.deepOrange : Theme.of(context).iconTheme.color),
              onPressed: () => ref.read(dashboardTabProvider.notifier).setIndex(2),
            ),
          ],
          if (!isLoggedIn) ...[
            if (isWeb) ...[
              TextButton(
                onPressed: () => context.push('/login?next=/home'),
                child: Text('Login', style: TextStyle(color: Theme.of(context).iconTheme.color)),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12.0, left: 4.0, top: 10, bottom: 10),
                child: ElevatedButton(
                  onPressed: () => context.push('/register?next=/home'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: const Text('Sign Up', style: TextStyle(fontSize: 14)),
                ),
              ),
            ] else ...[
              IconButton(
                icon: const Icon(Icons.login),
                onPressed: () => context.push('/login?next=/home'),
                tooltip: 'Login',
              ),
            ]
          ] else ...[
            if (isWeb) ...[
              TextButton.icon(
                onPressed: () => ref.read(dashboardTabProvider.notifier).setIndex(3),
                icon: Icon(Icons.person, color: currentIndex == 3 ? Colors.deepOrange : Colors.grey),
                label: Text('Profile', style: TextStyle(color: currentIndex == 3 ? Colors.deepOrange : Colors.grey)),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 16.0, left: 8.0),
                child: TextButton.icon(
                  onPressed: () => ref.read(authRepositoryProvider).signOut(),
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text('Logout', style: TextStyle(color: Colors.red)),
                ),
              ),
            ] else ...[
              IconButton(
                icon: Icon(Icons.person_outline, color: currentIndex == 3 ? Colors.deepOrange : Theme.of(context).iconTheme.color),
                onPressed: () => ref.read(dashboardTabProvider.notifier).setIndex(3),
                tooltip: 'Profile',
              ),
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.red),
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
                tooltip: 'Logout',
              ),
            ],
          ],
        ],
      ),
      body: IndexedStack(
        index: currentIndex,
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
          currentIndex: currentIndex,
          onTap: (index) => ref.read(dashboardTabProvider.notifier).setIndex(index),
          selectedItemColor: Colors.deepOrange,
          unselectedItemColor: Colors.grey,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          backgroundColor: Theme.of(context).cardColor,
          elevation: 0,
          items: bottomNavItems,
        ),
      ) : null,
    );
  }
}
