import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../admin/data/admin_repository.dart';
import '../../../admin/data/models/product_model.dart';
import '../widgets/product_grid.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  final String? categoryId;
  final String? categoryName;

  const ProductsScreen({
    super.key,
    this.categoryId,
    this.categoryName,
  });

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  String _searchQuery = '';
  String _sortBy = 'Popularity'; // Popularity, Price: Low to High, Price: High to Low

  @override
  Widget build(BuildContext context) {
    // Determine which stream to use based on arguments
    final productsStream = widget.categoryId != null
        ? ref.watch(adminRepositoryProvider).getProductsByCategory(widget.categoryId!)
        : ref.watch(adminRepositoryProvider).getProducts();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName ?? 'Products', style: const TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: StreamBuilder(
        stream: productsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.deepOrange));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          var products = snapshot.data ?? [];

          // Client-side search filtering
          if (_searchQuery.isNotEmpty) {
            products = products.where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
          }

          // Client-side sorting
          if (_sortBy == 'Price: Low to High') {
            products.sort((a, b) => (a.discountPrice > 0 ? a.discountPrice : a.price).compareTo((b.discountPrice > 0 ? b.discountPrice : b.price)));
          } else if (_sortBy == 'Price: High to Low') {
            products.sort((a, b) => (b.discountPrice > 0 ? b.discountPrice : b.price).compareTo((a.discountPrice > 0 ? a.discountPrice : a.price)));
          }

          return Column(
            children: [
              // Search & Filter Bar
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            hintText: 'Search products...',
                            icon: Icon(Icons.search, color: Colors.grey),
                          ),
                          onChanged: (val) {
                            setState(() {
                              _searchQuery = val;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _showFilterSheet(context, products),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _hasActiveFilters() ? Colors.deepOrange : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.filter_list, color: _hasActiveFilters() ? Colors.white : Theme.of(context).iconTheme.color),
                      ),
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        setState(() {
                          _sortBy = value;
                        });
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'Popularity', child: Text('Popularity')),
                        const PopupMenuItem(value: 'Price: Low to High', child: Text('Price: Low to High')),
                        const PopupMenuItem(value: 'Price: High to Low', child: Text('Price: High to Low')),
                      ],
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.deepOrange.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.sort, color: Colors.deepOrange),
                      ),
                    ),
                  ],
                ),
              ),

              // Product Grid
              Expanded(
                child: ProductGrid(products: _applyFilters(products)),
              ),
            ],
          );
        },
      ),
    );
  }

  // Filter State
  double _minPrice = 0;
  double _maxPrice = 1000;
  bool _inStockOnly = false;
  String? _selectedBrand;

  bool _hasActiveFilters() {
    return _minPrice > 0 || _maxPrice < 1000 || _inStockOnly || _selectedBrand != null;
  }

  List<ProductModel> _applyFilters(List<ProductModel> products) {
    var filtered = products.where((p) {
      final price = p.discountPrice > 0 && p.discountPrice < p.price ? p.discountPrice : p.price;
      if (price < _minPrice || price > _maxPrice) return false;
      if (_inStockOnly && p.stockQuantity <= 0) return false;
      if (_selectedBrand != null && p.brand != _selectedBrand) return false;
      return true;
    }).toList();

    // Client-side search filtering
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }

    // Client-side sorting
    if (_sortBy == 'Price: Low to High') {
      filtered.sort((a, b) => (a.discountPrice > 0 ? a.discountPrice : a.price).compareTo((b.discountPrice > 0 ? b.discountPrice : b.price)));
    } else if (_sortBy == 'Price: High to Low') {
      filtered.sort((a, b) => (b.discountPrice > 0 ? b.discountPrice : b.price).compareTo((a.discountPrice > 0 ? a.discountPrice : a.price)));
    }

    return filtered;
  }

  void _showFilterSheet(BuildContext context, List<ProductModel> allProducts) {
    final brands = allProducts.map((p) => p.brand).where((b) => b.isNotEmpty).toSet().toList();
    brands.sort();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Filters', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  
                  const Text('Price Range', style: TextStyle(fontWeight: FontWeight.bold)),
                  RangeSlider(
                    values: RangeValues(_minPrice, _maxPrice),
                    min: 0,
                    max: 1000,
                    divisions: 100,
                    activeColor: Colors.deepOrange,
                    labels: RangeLabels('₹${_minPrice.round()}', '₹${_maxPrice.round()}'),
                    onChanged: (values) {
                      setModalState(() {
                        _minPrice = values.start;
                        _maxPrice = values.end;
                      });
                      setState(() {});
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('In Stock Only', style: TextStyle(fontWeight: FontWeight.bold)),
                    contentPadding: EdgeInsets.zero,
                    activeColor: Colors.deepOrange,
                    value: _inStockOnly,
                    onChanged: (val) {
                      setModalState(() => _inStockOnly = val);
                      setState(() {});
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  if (brands.isNotEmpty) ...[
                    const Text('Brand', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: brands.map((brand) {
                        final isSelected = _selectedBrand == brand;
                        return ChoiceChip(
                          label: Text(brand),
                          selected: isSelected,
                          selectedColor: Colors.deepOrange.shade100,
                          onSelected: (selected) {
                            setModalState(() => _selectedBrand = selected ? brand : null);
                            setState(() {});
                          },
                        );
                      }).toList(),
                    ),
                  ],
                  
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Apply Filters', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }
        );
      }
    );
  }
}
