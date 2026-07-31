import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../admin/data/admin_repository.dart';
import '../../../admin/data/models/product_model.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../profile/presentation/providers/favorites_provider.dart';
import '../providers/dashboard_provider.dart';
import 'package:go_router/go_router.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String productId;

  const ProductDetailScreen({super.key, required this.productId});

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  int _currentImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    // We get all products and find the one with the matching ID.
    // In a real large-scale app, we might want a specific getProduct(id) method.
    final productsStream = ref.watch(adminRepositoryProvider).getProducts();

    return StreamBuilder<List<ProductModel>>(
      stream: productsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'Error loading product details: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.deepOrange)));
        }
        
        final products = snapshot.data ?? [];
        final product = products.firstWhere(
          (p) => p.id == widget.productId,
          orElse: () => ProductModel.empty(),
        );

        if (product.id.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Not Found')),
            body: const Center(child: Text('Product not found.')),
          );
        }

        final hasDiscount = product.discountPrice > 0 && product.discountPrice < product.price;
        final displayPrice = hasDiscount ? product.discountPrice : product.price;
        final isFavorite = ref.watch(favoritesProvider).contains(product.id);
        final cartQty = ref.watch(cartProvider.notifier).getQuantity(product.id);

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                decoration: BoxDecoration(color: Theme.of(context).cardColor, shape: BoxShape.circle),
                child: const BackButton(),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Container(
                  decoration: BoxDecoration(color: Theme.of(context).cardColor, shape: BoxShape.circle),
                  child: IconButton(
                    icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: isFavorite ? Colors.red : Theme.of(context).iconTheme.color),
                    onPressed: () {
                      ref.read(favoritesProvider.notifier).toggleFavorite(product.id);
                    },
                  ),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Carousel
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.4,
                  child: Stack(
                    children: [
                      PageView.builder(
                        itemCount: product.imageUrls.isEmpty ? 1 : product.imageUrls.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentImageIndex = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          if (product.imageUrls.isEmpty) {
                            return Container(color: Colors.grey.shade200, child: const Icon(Icons.fastfood, size: 100, color: Colors.grey));
                          }
                          return CachedNetworkImage(
                            imageUrl: product.imageUrls[index],
                            fit: BoxFit.cover,
                            width: double.infinity,
                          );
                        },
                      ),
                      if (product.imageUrls.length > 1)
                        Positioned(
                          bottom: 16,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              product.imageUrls.length,
                              (index) => Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                width: _currentImageIndex == index ? 24 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: _currentImageIndex == index ? Colors.deepOrange : Colors.white.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Product Info
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (product.brand.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.deepOrange.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(product.brand, style: TextStyle(color: Colors.deepOrange.shade700, fontWeight: FontWeight.bold)),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        product.name,
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Text('₹${displayPrice.toStringAsFixed(2)}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.deepOrange)),
                          if (hasDiscount) ...[
                            const SizedBox(width: 12),
                            Text('₹${product.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, color: Colors.grey, decoration: TextDecoration.lineThrough)),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(8)),
                              child: Text('${((product.price - product.discountPrice) / product.price * 100).toStringAsFixed(0)}% OFF', style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(
                        product.description.isNotEmpty ? product.description : 'No description available for this product.',
                        style: TextStyle(fontSize: 15, color: Colors.grey.shade600, height: 1.5),
                      ),
                      const SizedBox(height: 24),

                      // Additional details like stock or SKU could go here
                      Row(
                        children: [
                          Icon(product.stockQuantity > 0 ? Icons.check_circle : Icons.cancel, color: product.stockQuantity > 0 ? Colors.green : Colors.red, size: 20),
                          const SizedBox(width: 8),
                          Text(product.stockQuantity > 0 ? 'In Stock (${product.stockQuantity})' : 'Out of Stock', style: TextStyle(fontWeight: FontWeight.w600, color: product.stockQuantity > 0 ? Colors.green : Colors.red)),
                        ],
                      ),
                      const SizedBox(height: 100), // Bottom padding for fixed button
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Bottom Add to Cart Bar
          bottomNavigationBar: SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5)),
                ],
              ),
              child: Row(
                children: [
                  if (cartQty > 0)
                    Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.green.shade200),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove, color: Colors.green),
                            onPressed: () => ref.read(cartProvider.notifier).removeItem(product.id),
                          ),
                          Text(cartQty.toString(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                          IconButton(
                            icon: const Icon(Icons.add, color: Colors.green),
                            onPressed: () => ref.read(cartProvider.notifier).addItem(product),
                          ),
                        ],
                      ),
                    ),
                  if (cartQty > 0) const SizedBox(width: 16),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: product.stockQuantity > 0 
                            ? () {
                                if (cartQty == 0) {
                                  ref.read(cartProvider.notifier).addItem(product);
                                } else {
                                  ref.read(dashboardTabProvider.notifier).setIndex(2);
                                  context.go('/home');
                                }
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepOrange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text(cartQty == 0 ? 'Add to Cart' : 'View in Cart', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
