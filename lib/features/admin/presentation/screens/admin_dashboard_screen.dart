import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/database_service.dart';
import '../../../profile/data/models/order_model.dart';
import '../../data/admin_repository.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class AdminDashboardScreen extends ConsumerWidget {
  final Function(int)? onNavigate;

  const AdminDashboardScreen({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(adminRepositoryProvider);
    final userModel = ref.watch(userModelProvider).value;
    final userName = userModel?.name ?? 'Admin';
    final dbService = ref.watch(databaseServiceProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Dashboard', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
        elevation: 0.5,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: StreamBuilder<List<OrderModel>>(
        stream: dbService.getAllOrdersStream(),
        builder: (context, ordersSnapshot) {
          final orders = ordersSnapshot.data ?? [];
          final ordersLoading = ordersSnapshot.connectionState == ConnectionState.waiting;

          // Compute analytics
          double totalRevenue = 0.0;
          int activeOrdersCount = 0;
          int completedOrdersCount = 0;

          for (final order in orders) {
            if (order.status != 'Cancelled') {
              totalRevenue += order.totalAmount;
            }
            if (order.status != 'Delivered' && order.status != 'Cancelled') {
              activeOrdersCount++;
            } else if (order.status == 'Delivered') {
              completedOrdersCount++;
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, $userName!',
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Here is what is happening in your store today.',
                          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                    // Quick stats pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.deepOrange.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.fiber_manual_record, color: Colors.green, size: 10),
                          const SizedBox(width: 6),
                          Text(
                            'Live Sync Active',
                            style: TextStyle(color: Colors.deepOrange.shade800, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Interactive Stats Cards Grid
                LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount = constraints.maxWidth > 800 ? 4 : (constraints.maxWidth > 600 ? 2 : 2);
                    return GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.3,
                      children: [
                        _buildInteractiveCard(
                          title: 'Total Revenue',
                          value: '₹${totalRevenue.toStringAsFixed(2)}',
                          subtitle: 'All successful sales',
                          icon: Icons.currency_rupee,
                          color: Colors.green,
                          isLoading: ordersLoading,
                        ),
                        _buildInteractiveCard(
                          title: 'Active Orders',
                          value: '$activeOrdersCount',
                          subtitle: 'Awaiting dispatch',
                          icon: Icons.pending_actions,
                          color: Colors.orange,
                          isLoading: ordersLoading,
                          onTap: () => onNavigate?.call(8), // Redirect to Orders tab
                        ),
                        _buildInteractiveCard(
                          title: 'Completed Orders',
                          value: '$completedOrdersCount',
                          subtitle: 'Successfully delivered',
                          icon: Icons.task_alt,
                          color: Colors.blue,
                          isLoading: ordersLoading,
                          onTap: () => onNavigate?.call(8),
                        ),
                        _buildInteractiveCard(
                          title: 'Total Products',
                          valueStream: repo.getProducts().map((list) => list.length.toString()),
                          subtitle: 'Listed items in menu',
                          icon: Icons.fastfood_outlined,
                          color: Colors.deepOrange,
                          onTap: () => onNavigate?.call(3), // Redirect to Products tab
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),

                // Quick shortcuts row
                const Text(
                  'Quick Actions',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildShortcutButton(
                      context,
                      label: 'Add Category',
                      icon: Icons.grid_on,
                      color: Colors.indigo,
                      onTap: () => onNavigate?.call(1),
                    ),
                    const SizedBox(width: 12),
                    _buildShortcutButton(
                      context,
                      label: 'Add Product',
                      icon: Icons.add_shopping_cart,
                      color: Colors.pink,
                      onTap: () => onNavigate?.call(3),
                    ),
                    const SizedBox(width: 12),
                    _buildShortcutButton(
                      context,
                      label: 'Edit Banners',
                      icon: Icons.photo_library,
                      color: Colors.teal,
                      onTap: () => onNavigate?.call(5),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // Recent Orders Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Orders',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                    ),
                    TextButton(
                      onPressed: () => onNavigate?.call(8),
                      child: const Row(
                        children: [
                          Text('View All', style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold)),
                          Icon(Icons.chevron_right, color: Colors.deepOrange, size: 18),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (ordersLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24.0),
                    child: Center(child: CircularProgressIndicator(color: Colors.deepOrange)),
                  )
                else if (orders.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.inbox, size: 60, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        const Text('No orders placed yet.', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: orders.length > 5 ? 5 : orders.length,
                    itemBuilder: (context, index) {
                      final order = orders[index];
                      final date = order.createdAt;
                      final dateStr = '${date.hour.pad}:${date.minute.pad}';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        child: ListTile(
                          onTap: () => onNavigate?.call(8),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: _getStatusColor(order.status).withOpacity(0.1),
                            child: Icon(
                              _getStatusIcon(order.status),
                              color: _getStatusColor(order.status),
                              size: 20,
                            ),
                          ),
                          title: Text(
                            'Order #${order.id.substring(order.id.length > 6 ? order.id.length - 6 : 0)}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                '${order.items.length} items | Total: ₹${order.totalAmount.toStringAsFixed(2)}',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(order.status).withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  order.status,
                                  style: TextStyle(
                                    color: _getStatusColor(order.status),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(dateStr, style: TextStyle(color: Colors.grey.shade400, fontSize: 11)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInteractiveCard({
    required String title,
    String? value,
    Stream<String>? valueStream,
    required String subtitle,
    required IconData icon,
    required Color color,
    bool isLoading = false,
    VoidCallback? onTap,
  }) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 18),
            ),
          ],
        ),
        const SizedBox(height: 12),
        isLoading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
            : (valueStream != null
                ? StreamBuilder<String>(
                    stream: valueStream,
                    builder: (context, snapshot) {
                      return Text(
                        snapshot.data ?? '0',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                      );
                    },
                  )
                : Text(
                    value ?? '0',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                  )),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.all(16.0), child: content),
        ),
      ),
    );
  }

  Widget _buildShortcutButton(BuildContext context, {required String label, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Expanded(
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Placed': return Colors.blue;
      case 'Payment Verified': return Colors.teal;
      case 'Accepted': return Colors.indigo;
      case 'Preparing': return Colors.amber.shade800;
      case 'Out for Delivery': return Colors.purple;
      case 'Delivered': return Colors.green;
      case 'Cancelled': return Colors.red;
      default: return Colors.orange;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Placed': return Icons.shopping_basket;
      case 'Payment Verified': return Icons.verified_user;
      case 'Accepted': return Icons.check;
      case 'Preparing': return Icons.soup_kitchen;
      case 'Out for Delivery': return Icons.delivery_dining;
      case 'Delivered': return Icons.home;
      case 'Cancelled': return Icons.close;
      default: return Icons.help_outline;
    }
  }
}

extension IntPad on int {
  String get pad => toString().padLeft(2, '0');
}
