import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import 'admin_dashboard_screen.dart'; // We'll make this the first tab
import 'admin_categories_screen.dart';
import 'admin_subcategories_screen.dart';
import 'admin_products_screen.dart';
import 'admin_settings_screen.dart';
import 'admin_banners_screen.dart';
import 'admin_hero_images_screen.dart';
import 'admin_address_screen.dart';
import 'admin_orders_screen.dart';

class AdminLayoutScreen extends ConsumerStatefulWidget {
  const AdminLayoutScreen({super.key});

  @override
  ConsumerState<AdminLayoutScreen> createState() => _AdminLayoutScreenState();
}

class _AdminLayoutScreenState extends ConsumerState<AdminLayoutScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    AdminDashboardScreen(
      onNavigate: (index) {
        setState(() => _selectedIndex = index);
      },
    ),
    const AdminCategoriesScreen(),
    const AdminSubCategoriesScreen(),
    const AdminProductsScreen(),
    const AdminSettingsScreen(),
    const AdminBannersScreen(),
    const AdminHeroImagesScreen(),
    const AdminAddressScreen(),
    const AdminOrdersScreen(),
  ];

  final List<NavigationRailDestination> _destinations = const [
    NavigationRailDestination(icon: Icon(Icons.dashboard), label: Text('Dashboard')),
    NavigationRailDestination(icon: Icon(Icons.category), label: Text('Categories')),
    NavigationRailDestination(icon: Icon(Icons.list_alt), label: Text('Sub Categories')),
    NavigationRailDestination(icon: Icon(Icons.shopping_bag), label: Text('Products')),
    NavigationRailDestination(icon: Icon(Icons.settings), label: Text('App Settings')),
    NavigationRailDestination(icon: Icon(Icons.image), label: Text('Banners')),
    NavigationRailDestination(icon: Icon(Icons.view_carousel), label: Text('Hero Images')),
    NavigationRailDestination(icon: Icon(Icons.map), label: Text('Store Address')),
    NavigationRailDestination(icon: Icon(Icons.receipt_long), label: Text('Orders')),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 800;
    final user = ref.watch(currentUserProvider);
    final userModel = ref.watch(userModelProvider).value;

    return Scaffold(
      appBar: isDesktop
          ? null
          : AppBar(
              title: const Text('Admin Panel'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () => ref.read(authRepositoryProvider).signOut(),
                )
              ],
            ),
      drawer: isDesktop
          ? null
          : Drawer(
              child: Column(
                children: [
                  UserAccountsDrawerHeader(
                    accountName: Text(userModel?.name ?? user?.displayName ?? 'Admin'),
                    accountEmail: Text(user?.email ?? 'No email'),
                    decoration: const BoxDecoration(color: Colors.deepOrange),
                    currentAccountPicture: user?.photoURL != null
                        ? CircleAvatar(backgroundImage: NetworkImage(user!.photoURL!))
                        : const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, color: Colors.deepOrange)),
                  ),
                  for (int i = 0; i < _destinations.length; i++)
                    ListTile(
                      leading: _destinations[i].icon,
                      title: _destinations[i].label,
                      selected: _selectedIndex == i,
                      onTap: () {
                        setState(() => _selectedIndex = i);
                        Navigator.pop(context); // Close drawer
                      },
                    ),
                ],
              ),
            ),
      body: Row(
        children: [
          if (isDesktop)
            NavigationRail(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (int index) {
                setState(() => _selectedIndex = index);
              },
              extended: true,
              destinations: _destinations,
              trailing: Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: TextButton.icon(
                      icon: const Icon(Icons.logout),
                      label: const Text('Logout'),
                      onPressed: () => ref.read(authRepositoryProvider).signOut(),
                    ),
                  ),
                ),
              ),
            ),
          if (isDesktop) const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: _pages[_selectedIndex],
          ),
        ],
      ),
    );
  }
}
