import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';

import '../../../admin/data/models/product_model.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../profile/presentation/providers/favorites_provider.dart';
import '../providers/dashboard_provider.dart';

class ProductGrid extends ConsumerWidget {
  final List<ProductModel> products;

  const ProductGrid({super.key, required this.products});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text('No products found', style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.7,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final hasDiscount = product.discountPrice > 0 && product.discountPrice < product.price;
        final displayPrice = hasDiscount ? product.discountPrice : product.price;
        final isFavorite = ref.watch(favoritesProvider).contains(product.id);
        final cartQty = ref.watch(cartProvider.notifier).getQuantity(product.id);

        return GestureDetector(
          onTap: () {
            context.push('/product-detail/${product.id}');
          },
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
              ],
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                Expanded(
                  flex: 3,
                  child: Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: product.imageUrls.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: product.imageUrls.first,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(color: Colors.grey.shade100, child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
                                errorWidget: (context, url, error) => Container(color: Colors.grey.shade200, child: const Icon(Icons.fastfood, color: Colors.grey)),
                              )
                            : Container(color: Colors.grey.shade200, child: const Icon(Icons.fastfood, color: Colors.grey, size: 40)),
                      ),
                      
                      // Favorite Icon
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
                              color: Theme.of(context).cardColor,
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
                      
                      // Discount Badge
                      if (hasDiscount)
                        Positioned(
                          top: 8,
                          left: 8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('SALE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ),
                    ],
                  ),
                ),
                
                // Details
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (product.brand.isNotEmpty)
                          Text(product.brand, style: TextStyle(fontSize: 10, color: Colors.deepOrange.shade400, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                          product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Text('₹${displayPrice.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                            if (hasDiscount) ...[
                              const SizedBox(width: 4),
                              Text('₹${product.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 10, color: Colors.grey, decoration: TextDecoration.lineThrough)),
                            ],
                          ],
                        ),
                        const SizedBox(height: 8),
                        
                        // Add to Cart Button
                        cartQty == 0
                            ? SizedBox(
                                width: double.infinity,
                                height: 32,
                                child: ElevatedButton(
                                  onPressed: () {
                                    ref.read(cartProvider.notifier).addItem(product);
                                    ref.read(dashboardTabProvider.notifier).setIndex(2);
                                    context.go('/home');
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Theme.of(context).cardColor,
                                    foregroundColor: Colors.green,
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: const BorderSide(color: Colors.green)),
                                  ),
                                  child: const Text('ADD', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                ),
                              )
                            : Container(
                                width: double.infinity,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.green),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    GestureDetector(
                                      onTap: () => ref.read(cartProvider.notifier).removeItem(product.id),
                                      child: const Icon(Icons.remove, color: Colors.green, size: 16),
                                    ),
                                    Text(cartQty.toString(), style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 14)),
                                    GestureDetector(
                                      onTap: () => ref.read(cartProvider.notifier).addItem(product),
                                      child: const Icon(Icons.add, color: Colors.green, size: 16),
                                    ),
                                  ],
                                ),
                              ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
