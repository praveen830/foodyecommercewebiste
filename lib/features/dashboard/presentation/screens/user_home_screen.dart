import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../admin/data/models/product_model.dart';
import '../providers/products_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../profile/presentation/providers/favorites_provider.dart';
import '../../../../core/theme/glassmorphism.dart';

class UserHomeScreen extends ConsumerStatefulWidget {
  const UserHomeScreen({super.key});

  @override
  ConsumerState<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends ConsumerState<UserHomeScreen> {
  String _searchQuery = '';
  String? _selectedBrand;

  @override
  Widget build(BuildContext context) {
    final productsAsyncValue = ref.watch(productsProvider);
    final cartItems = ref.watch(cartProvider);
    final cartTotal = ref.read(cartProvider.notifier).totalPrice;
    final cartCount = ref.read(cartProvider.notifier).totalItems;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.deepOrange, size: 20),
                const SizedBox(width: 4),
                const Text('Home', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
                const Icon(Icons.keyboard_arrow_down, color: Colors.black, size: 20),
              ],
            ),
            Text('123 Main Street, New York...', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey.shade100,
            ),
            child: IconButton(
              icon: const Icon(Icons.person_outline, color: Colors.black),
              onPressed: () {},
            ),
          )
        ],
      ),
      body: Stack(
        children: [
          productsAsyncValue.when(
            data: (allProducts) {
              // Extract unique brands (sellers)
              final brands = allProducts.map((p) => p.brand).where((b) => b.isNotEmpty).toSet().toList();
              brands.sort();

              // Filter products based on search query and selected brand
              final filteredProducts = allProducts.where((p) {
                final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase());
                final matchesBrand = _selectedBrand == null || p.brand == _selectedBrand;
                return matchesSearch && matchesBrand && p.isAvailable;
              }).toList();

              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Search Bar
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                              ],
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: 'Search for restaurants, items or more',
                                hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                                prefixIcon: const Icon(Icons.search, color: Colors.deepOrange),
                                suffixIcon: const Icon(Icons.mic, color: Colors.deepOrange),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                              ),
                              onChanged: (val) {
                                setState(() {
                                  _searchQuery = val;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Hero Banner Carousel
                          SizedBox(
                            height: 160,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                _buildPromoBanner(Colors.orange.shade100, '50% OFF', 'Up to \$10', 'assets/food1.png'),
                                _buildPromoBanner(Colors.blue.shade100, 'Free Delivery', 'On orders > \$20', 'assets/food2.png'),
                                _buildPromoBanner(Colors.green.shade100, 'Buy 1 Get 1', 'On selected items', 'assets/food3.png'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          
                          // Top Brands (Horizontal List)
                          if (brands.isNotEmpty) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Top Brands For You', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                                if (_selectedBrand != null)
                                  TextButton(
                                    onPressed: () => setState(() => _selectedBrand = null),
                                    child: const Text('Clear', style: TextStyle(color: Colors.deepOrange)),
                                  )
                              ],
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 100,
                              child: ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: brands.length,
                                itemBuilder: (context, index) {
                                  final brand = brands[index];
                                  final isSelected = brand == _selectedBrand;
                                  return GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _selectedBrand = isSelected ? null : brand;
                                      });
                                    },
                                    child: Container(
                                      width: 80,
                                      margin: const EdgeInsets.only(right: 16),
                                      child: Column(
                                        children: [
                                          Container(
                                            height: 64,
                                            width: 64,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Colors.white,
                                              boxShadow: [
                                                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4)),
                                              ],
                                              border: isSelected ? Border.all(color: Colors.deepOrange, width: 2) : null,
                                            ),
                                            child: const Center(child: Icon(Icons.storefront, color: Colors.grey, size: 28)),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            brand,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                              color: isSelected ? Colors.deepOrange : Colors.black87,
                                            ),
                                            textAlign: TextAlign.center,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                          
                          const Text('Recommended For You', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),

                  // Product List (Zomato style)
                  if (filteredProducts.isEmpty)
                    SliverToBoxAdapter(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            children: [
                              Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 16),
                              Text('No products found', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final product = filteredProducts[index];
                          return _buildFoodItemCard(product);
                        },
                        childCount: filteredProducts.length,
                      ),
                    ),
                    
                  SliverToBoxAdapter(child: SizedBox(height: cartCount > 0 ? 100 : 32)),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator(color: Colors.deepOrange)),
            error: (e, _) => Center(child: Text('Error: $e')),
          ),

          // Floating Cart Bar
          if (cartCount > 0)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: GestureDetector(
                onTap: () {
                  // Navigate to cart tab - we'll handle this from layout screen
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Go to Cart Tab')));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade700,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(color: Colors.green.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5)),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('$cartCount ITEM${cartCount > 1 ? 'S' : ''}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          Text('\$${cartTotal.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const Row(
                        children: [
                          Text('View Cart', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_right, color: Colors.white),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPromoBanner(Color bgColor, String title, String subtitle, String imagePath) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            bottom: -20,
            child: Icon(Icons.fastfood, size: 120, color: Colors.white.withOpacity(0.3)),
          ),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.black87)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.black54)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFoodItemCard(ProductModel product) {
    final hasDiscount = product.discountPrice > 0 && product.discountPrice < product.price;
    final displayPrice = hasDiscount ? product.discountPrice : product.price;
    final isFavorite = ref.watch(favoritesProvider).contains(product.id);
    final cartQty = ref.watch(cartProvider.notifier).getQuantity(product.id);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Text Content
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (product.brand.isNotEmpty)
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.orange, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        product.brand,
                        style: TextStyle(fontSize: 12, color: Colors.deepOrange.shade400, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                const SizedBox(height: 8),
                Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: -0.5),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      '\$${displayPrice.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                    if (hasDiscount) ...[
                      const SizedBox(width: 8),
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 12, color: Colors.grey, decoration: TextDecoration.lineThrough),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  product.description.isNotEmpty ? product.description : 'Delicious food made with fresh ingredients.',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          
          const SizedBox(width: 16),
          
          // Image and Add Button
          Expanded(
            flex: 4,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  height: 130,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.grey.shade100,
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: product.imageUrls.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: product.imageUrls.first,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(color: Colors.grey.shade100, child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
                          errorWidget: (context, url, error) => const Icon(Icons.fastfood, color: Colors.grey),
                        )
                      : const Icon(Icons.fastfood, size: 40, color: Colors.grey),
                ),
                
                // Favorite Heart
                Positioned(
                  top: 8,
                  right: 8,
                  child: GestureDetector(
                    onTap: () {
                      ref.read(favoritesProvider.notifier).toggleFavorite(product.id);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(isFavorite ? 'Removed from favorites' : 'Added to favorites'),
                        duration: const Duration(seconds: 1),
                      ));
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2)),
                        ],
                      ),
                      child: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: isFavorite ? Colors.red : Colors.grey,
                        size: 16,
                      ),
                    ),
                  ),
                ),
                
                // Add Button
                Positioned(
                  bottom: -15,
                  child: cartQty == 0
                      ? GestureDetector(
                          onTap: () => ref.read(cartProvider.notifier).addItem(product),
                          child: Container(
                            width: 100,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2)),
                              ],
                            ),
                            child: const Center(
                              child: Text('ADD', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1)),
                            ),
                          ),
                        )
                      : Container(
                          width: 100,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.green),
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4, offset: const Offset(0, 2)),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              GestureDetector(
                                onTap: () => ref.read(cartProvider.notifier).removeItem(product.id),
                                child: const Icon(Icons.remove, color: Colors.green, size: 18),
                              ),
                              Text(cartQty.toString(), style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
                              GestureDetector(
                                onTap: () => ref.read(cartProvider.notifier).addItem(product),
                                child: const Icon(Icons.add, color: Colors.green, size: 18),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
