import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../providers/favorites_provider.dart';
import '../../../dashboard/presentation/providers/products_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteIds = ref.watch(favoritesProvider);
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Favorites', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: favoriteIds.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('No favorites yet!', style: TextStyle(fontSize: 20, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Items you like will appear here.', style: TextStyle(color: Colors.grey.shade500)),
                ],
              ),
            )
          : productsAsync.when(
              data: (products) {
                final favProducts = products.where((p) => favoriteIds.contains(p.id)).toList();
                
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: favProducts.length,
                  itemBuilder: (context, index) {
                    final product = favProducts[index];
                    final hasDiscount = product.discountPrice > 0 && product.discountPrice < product.price;
                    final displayPrice = hasDiscount ? product.discountPrice : product.price;
                    final cartQty = ref.watch(cartProvider.notifier).getQuantity(product.id);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
                        ],
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          // Image
                          Container(
                            height: 80,
                            width: 80,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.grey.shade100,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: product.imageUrls.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: product.imageUrls.first,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                    errorWidget: (context, url, error) => const Icon(Icons.fastfood, color: Colors.grey),
                                  )
                                : const Icon(Icons.fastfood, size: 30, color: Colors.grey),
                          ),
                          const SizedBox(width: 16),
                          
                          // Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '\$${displayPrice.toStringAsFixed(2)}',
                                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                                ),
                                const SizedBox(height: 8),
                                
                                // Actions
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    GestureDetector(
                                      onTap: () => ref.read(favoritesProvider.notifier).toggleFavorite(product.id),
                                      child: const Text('Remove', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
                                    ),
                                    
                                    cartQty == 0
                                        ? GestureDetector(
                                            onTap: () => ref.read(cartProvider.notifier).addItem(product),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(6),
                                                border: Border.all(color: Colors.green),
                                              ),
                                              child: const Text('ADD', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                                            ),
                                          )
                                        : Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: Colors.green),
                                            ),
                                            child: Row(
                                              children: [
                                                GestureDetector(
                                                  onTap: () => ref.read(cartProvider.notifier).removeItem(product.id),
                                                  child: const Icon(Icons.remove, color: Colors.green, size: 14),
                                                ),
                                                const SizedBox(width: 8),
                                                Text(cartQty.toString(), style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                                                const SizedBox(width: 8),
                                                GestureDetector(
                                                  onTap: () => ref.read(cartProvider.notifier).addItem(product),
                                                  child: const Icon(Icons.add, color: Colors.green, size: 14),
                                                ),
                                              ],
                                            ),
                                          ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: Colors.deepOrange)),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
    );
  }
}
