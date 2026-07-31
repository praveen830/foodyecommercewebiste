import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';

import '../../../admin/data/admin_repository.dart';
import '../../../admin/data/models/product_model.dart';
import '../../../admin/data/models/category_model.dart';
import '../../../admin/data/models/banner_model.dart';
import '../../../admin/data/models/hero_image_model.dart';
import '../providers/products_provider.dart';
import '../../../cart/presentation/providers/cart_provider.dart';
import '../../../profile/presentation/providers/favorites_provider.dart';
import '../../../profile/presentation/providers/address_provider.dart';
import '../providers/dashboard_provider.dart';

class UserHomeScreen extends ConsumerStatefulWidget {
  const UserHomeScreen({super.key});

  @override
  ConsumerState<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends ConsumerState<UserHomeScreen> {
  
  Widget _buildWelcomeBanner() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.deepOrange, Colors.orangeAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.deepOrange.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -30,
            child: CircleAvatar(
              radius: 80,
              backgroundColor: Colors.white.withOpacity(0.1),
            ),
          ),
          Positioned(
            left: -20,
            bottom: -40,
            child: CircleAvatar(
              radius: 60,
              backgroundColor: Colors.white.withOpacity(0.08),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.stars, color: Colors.white, size: 16),
                      SizedBox(width: 6),
                      Text(
                        'FOODY WELCOME',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Delivering Happiness\nTo Your Doorstep',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Explore the best cuisines, groceries, and dining spots near you.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = ref.watch(cartProvider.notifier).totalItems;
    final cartTotal = ref.watch(cartProvider.notifier).totalPrice;
    final searchQuery = ref.watch(searchQueryProvider);

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // FOODY Welcome Banner
                      _buildWelcomeBanner(),
                      const SizedBox(height: 24),
                      
                      // Hero Images
                      _buildHeroImages(ref),
                      const SizedBox(height: 24),
                      
                      // Categories (Horizontal List)
                      _buildCategories(ref),
                      const SizedBox(height: 24),
                      
                      // Promotional Banners
                      _buildPromotionalBanners(ref),
                      const SizedBox(height: 24),
                      
                      // Featured Products
                      const Text('Featured Products', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              // Featured Products List
              _buildFeaturedProducts(ref, searchQuery),
              
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: const Text('Trending Now', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                ),
              ),
              
              // Trending Products List
              _buildTrendingProducts(ref, searchQuery),
              
              SliverToBoxAdapter(child: SizedBox(height: cartCount > 0 ? 100 : 32)),
            ],
          ),

          // Floating Cart Bar
          if (cartCount > 0)
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  ref.read(dashboardTabProvider.notifier).setIndex(2);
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
                        Text('₹${cartTotal.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const Row(
                      children: [
                        Text('View Cart in Tab', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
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

  Widget _buildHeroImages(WidgetRef ref) {
    final heroStream = ref.watch(adminRepositoryProvider).getHeroImages();
    return StreamBuilder<List<HeroImageModel>>(
      stream: heroStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox.shrink();
        final heroes = snapshot.data!;
        
        return SizedBox(
          height: 160,
          child: PageView.builder(
            itemCount: heroes.length,
            itemBuilder: (context, index) {
              final hero = heroes[index];
              return Container(
                margin: const EdgeInsets.only(right: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CachedNetworkImage(
                          imageUrl: hero.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(color: Colors.grey.shade100, child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.broken_image, color: Colors.grey),
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [Colors.black.withOpacity(0.6), Colors.transparent],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildPromotionalBanners(WidgetRef ref) {
    final bannersStream = ref.watch(adminRepositoryProvider).getBanners();
    return StreamBuilder<List<BannerModel>>(
      stream: bannersStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox.shrink();
        final banners = snapshot.data!.where((b) => b.isEnabled).toList();
        if (banners.isEmpty) return const SizedBox.shrink();
        
        return SizedBox(
          height: 160,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: banners.length,
            itemBuilder: (context, index) {
              final banner = banners[index];
              return Container(
                width: 280,
                margin: const EdgeInsets.only(right: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: banner.imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: banner.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(color: Colors.grey.shade100, child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
                          errorWidget: (context, url, error) => Container(
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.broken_image, color: Colors.grey),
                          ),
                        )
                      : Container(color: Colors.grey.shade200),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCategories(WidgetRef ref) {
    final categoriesStream = ref.watch(adminRepositoryProvider).getCategories();
    return StreamBuilder<List<CategoryModel>>(
      stream: categoriesStream,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox.shrink();
        final categories = snapshot.data!;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                TextButton(
                  onPressed: () {
                    // Handled via Bottom Nav in Layout, or push directly
                    context.push('/categories'); // we can just push to products list with all if needed
                  },
                  child: const Text('See All', style: TextStyle(color: Colors.deepOrange)),
                )
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      context.push('/products?categoryId=${category.id}&categoryName=${Uri.encodeComponent(category.name)}');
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
                              color: Theme.of(context).cardColor,
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 4)),
                              ],
                            ),
                            child: ClipOval(
                              child: category.imageUrl.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: category.imageUrl,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => Container(color: Colors.grey.shade100, child: const Center(child: CircularProgressIndicator(strokeWidth: 2))),
                                      errorWidget: (context, url, error) => const Center(child: Icon(Icons.fastfood, color: Colors.grey, size: 28)),
                                    )
                                  : const Center(child: Icon(Icons.fastfood, color: Colors.grey, size: 28)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            category.name,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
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
          ],
        );
      },
    );
  }

  Widget _buildFeaturedProducts(WidgetRef ref, String searchQuery) {
    final featuredStream = ref.watch(adminRepositoryProvider).getFeaturedProducts();
    return StreamBuilder<List<ProductModel>>(
      stream: featuredStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: Text(
                  'Error loading featured products: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: CircularProgressIndicator(color: Colors.deepOrange),
              ),
            ),
          );
        }
        final products = snapshot.data ?? [];

        final filteredProducts = searchQuery.isNotEmpty
            ? products.where((p) => p.name.toLowerCase().contains(searchQuery.toLowerCase())).toList()
            : products;

        if (filteredProducts.isEmpty) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No featured products found.', textAlign: TextAlign.center),
            ),
          );
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              return _buildFoodItemCard(filteredProducts[index], ref, context);
            },
            childCount: filteredProducts.length,
          ),
        );
      },
    );
  }

  Widget _buildTrendingProducts(WidgetRef ref, String searchQuery) {
    final trendingStream = ref.watch(adminRepositoryProvider).getTrendingProducts();
    return StreamBuilder<List<ProductModel>>(
      stream: trendingStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: Text(
                  'Error loading trending products: ${snapshot.error}',
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: CircularProgressIndicator(color: Colors.deepOrange),
              ),
            ),
          );
        }
        final products = snapshot.data ?? [];

        final filteredProducts = searchQuery.isNotEmpty
            ? products.where((p) => p.name.toLowerCase().contains(searchQuery.toLowerCase())).toList()
            : products;

        if (filteredProducts.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              return _buildFoodItemCard(filteredProducts[index], ref, context);
            },
            childCount: filteredProducts.length,
          ),
        );
      },
    );
  }

  Widget _buildFoodItemCard(ProductModel product, WidgetRef ref, BuildContext context) {
    final hasDiscount = product.discountPrice > 0 && product.discountPrice < product.price;
    final displayPrice = hasDiscount ? product.discountPrice : product.price;
    final isFavorite = ref.watch(favoritesProvider).contains(product.id);
    final cartQty = ref.watch(cartProvider.notifier).getQuantity(product.id);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        context.push('/product-detail/${product.id}');
      },
      child: Container(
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
                        '₹${displayPrice.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      if (hasDiscount) ...[
                        const SizedBox(width: 8),
                        Text(
                          '₹${product.price.toStringAsFixed(2)}',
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
                        ? Image.network(
                            product.imageUrls.first,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => const Icon(Icons.fastfood, color: Colors.grey),
                          )
                        : const Icon(Icons.fastfood, size: 40, color: Colors.grey),
                  ),
                  
                  // Favorite Heart
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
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
                  
                  Positioned(
                    bottom: -15,
                    child: cartQty == 0
                        ? GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () {
                              ref.read(cartProvider.notifier).addItem(product);
                              ref.read(dashboardTabProvider.notifier).setIndex(2);
                            },
                            child: Container(
                              width: 100,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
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
                              color: Theme.of(context).cardColor,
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
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => ref.read(cartProvider.notifier).removeItem(product.id),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                                    child: Icon(Icons.remove, color: Colors.green, size: 18),
                                  ),
                                ),
                                Text(cartQty.toString(), style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 16)),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => ref.read(cartProvider.notifier).addItem(product),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                                    child: Icon(Icons.add, color: Colors.green, size: 18),
                                  ),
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
      ),
    );
  }
}
