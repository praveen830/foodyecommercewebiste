import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../data/admin_repository.dart';
import '../../data/models/category_model.dart';
import '../../data/models/subcategory_model.dart';
import '../../data/models/product_model.dart';
import '../../../media/data/cloudinary_service.dart';

class AdminProductsScreen extends ConsumerStatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  ConsumerState<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends ConsumerState<AdminProductsScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _discountController = TextEditingController();
  final _stockController = TextEditingController();
  final _brandController = TextEditingController();
  final _skuController = TextEditingController();

  String? _selectedCategoryId;
  String? _selectedSubCategoryId;
  
  bool _isAvailable = true;
  bool _isFeatured = false;
  bool _isTrending = false;

  List<XFile> _selectedImages = [];
  List<String> _existingImages = [];
  bool _isLoading = false;

  void _showAddEditDialog(List<CategoryModel> categories, List<SubCategoryModel> allSubCategories, [ProductModel? product]) {
    _nameController.text = product?.name ?? '';
    _descController.text = product?.description ?? '';
    _priceController.text = product?.price.toString() ?? '';
    _discountController.text = product?.discountPrice.toString() ?? '';
    _stockController.text = product?.stockQuantity.toString() ?? '';
    _brandController.text = product?.brand ?? '';
    _skuController.text = product?.sku ?? '';
    
    _selectedCategoryId = product?.categoryId;
    _selectedSubCategoryId = product?.subCategoryId;
    if (_selectedCategoryId == null && categories.isNotEmpty) {
      _selectedCategoryId = categories.first.id;
    }
    
    _isAvailable = product?.isAvailable ?? true;
    _isFeatured = product?.isFeatured ?? false;
    _isTrending = product?.isTrending ?? false;

    _selectedImages = [];
    _existingImages = product?.imageUrls ?? [];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            final filteredSubs = allSubCategories.where((s) => s.parentCategoryId == _selectedCategoryId).toList();
            if (!filteredSubs.any((s) => s.id == _selectedSubCategoryId)) {
              _selectedSubCategoryId = filteredSubs.isNotEmpty ? filteredSubs.first.id : null;
            }

            return AlertDialog(
              title: Text(product == null ? 'Add Product' : 'Edit Product'),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DropdownButtonFormField<String>(
                          value: _selectedCategoryId,
                          decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                          items: categories.map((cat) => DropdownMenuItem(value: cat.id, child: Text(cat.name))).toList(),
                          onChanged: (val) {
                            setStateDialog(() {
                              _selectedCategoryId = val;
                              _selectedSubCategoryId = null;
                            });
                          },
                          validator: (v) => v == null ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedSubCategoryId,
                          decoration: const InputDecoration(labelText: 'Sub Category', border: OutlineInputBorder()),
                          items: filteredSubs.map((sub) => DropdownMenuItem(value: sub.id, child: Text(sub.name))).toList(),
                          onChanged: (val) => setStateDialog(() => _selectedSubCategoryId = val),
                          validator: (v) => v == null ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: 'Product Name', border: OutlineInputBorder()),
                          validator: (v) => v!.isEmpty ? 'Required' : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _descController,
                          maxLines: 3,
                          decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: TextFormField(controller: _priceController, decoration: const InputDecoration(labelText: 'Price', border: OutlineInputBorder()), keyboardType: TextInputType.number)),
                            const SizedBox(width: 8),
                            Expanded(child: TextFormField(controller: _discountController, decoration: const InputDecoration(labelText: 'Discount Price', border: OutlineInputBorder()), keyboardType: TextInputType.number)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: TextFormField(controller: _stockController, decoration: const InputDecoration(labelText: 'Stock', border: OutlineInputBorder()), keyboardType: TextInputType.number)),
                            const SizedBox(width: 8),
                            Expanded(child: TextFormField(controller: _brandController, decoration: const InputDecoration(labelText: 'Brand', border: OutlineInputBorder()))),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(controller: _skuController, decoration: const InputDecoration(labelText: 'SKU', border: OutlineInputBorder())),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 16,
                          children: [
                            Row(mainAxisSize: MainAxisSize.min, children: [Checkbox(value: _isAvailable, onChanged: (v) => setStateDialog(() => _isAvailable = v!)), const Text('Available')]),
                            Row(mainAxisSize: MainAxisSize.min, children: [Checkbox(value: _isFeatured, onChanged: (v) => setStateDialog(() => _isFeatured = v!)), const Text('Featured')]),
                            Row(mainAxisSize: MainAxisSize.min, children: [Checkbox(value: _isTrending, onChanged: (v) => setStateDialog(() => _isTrending = v!)), const Text('Trending')]),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Align(alignment: Alignment.centerLeft, child: Text('Images:', style: TextStyle(fontWeight: FontWeight.bold))),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (var url in _existingImages)
                              Stack(
                                children: [
                                  CachedNetworkImage(imageUrl: url, width: 80, height: 80, fit: BoxFit.cover),
                                  Positioned(right: 0, top: 0, child: InkWell(onTap: () => setStateDialog(() => _existingImages.remove(url)), child: const Icon(Icons.cancel, color: Colors.red))),
                                ],
                              ),
                            for (var file in _selectedImages)
                              Stack(
                                children: [
                                  Image.network(file.path, width: 80, height: 80, fit: BoxFit.cover),
                                  Positioned(right: 0, top: 0, child: InkWell(onTap: () => setStateDialog(() => _selectedImages.remove(file)), child: const Icon(Icons.cancel, color: Colors.red))),
                                ],
                              ),
                            InkWell(
                              onTap: () async {
                                final ImagePicker picker = ImagePicker();
                                final List<XFile> images = await picker.pickMultiImage();
                                if (images.isNotEmpty) {
                                  setStateDialog(() => _selectedImages.addAll(images));
                                }
                              },
                              child: Container(
                                width: 80, height: 80, color: Colors.grey[300],
                                child: const Icon(Icons.add_a_photo, color: Colors.grey),
                              ),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: _isLoading
                      ? null
                      : () async {
                          if (!_formKey.currentState!.validate()) return;
                          if (_existingImages.isEmpty && _selectedImages.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select at least one image')));
                            return;
                          }

                          setStateDialog(() => _isLoading = true);
                          
                          try {
                            List<String> finalImages = List.from(_existingImages);
                            final cloud = CloudinaryService();
                            for (var img in _selectedImages) {
                              final uploadedUrl = await cloud.uploadImage(img);
                              if (uploadedUrl != null) finalImages.add(uploadedUrl);
                            }

                            final repo = ref.read(adminRepositoryProvider);
                            final pModel = ProductModel(
                              id: product?.id ?? '',
                              categoryId: _selectedCategoryId!,
                              subCategoryId: _selectedSubCategoryId!,
                              name: _nameController.text.trim(),
                              imageUrls: finalImages,
                              description: _descController.text.trim(),
                              price: double.tryParse(_priceController.text) ?? 0,
                              discountPrice: double.tryParse(_discountController.text) ?? 0,
                              stockQuantity: int.tryParse(_stockController.text) ?? 0,
                              brand: _brandController.text.trim(),
                              sku: _skuController.text.trim(),
                              isAvailable: _isAvailable,
                              isFeatured: _isFeatured,
                              isTrending: _isTrending,
                              createdAt: product?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
                            );

                            if (product == null) {
                              await repo.addProduct(pModel);
                            } else {
                              await repo.updateProduct(pModel);
                            }
                            if (context.mounted) Navigator.pop(context);
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                            }
                          } finally {
                            setStateDialog(() => _isLoading = false);
                          }
                        },
                  child: _isLoading ? const CircularProgressIndicator() : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final productsStream = ref.watch(adminRepositoryProvider).getProducts();
    final categoriesStream = ref.watch(adminRepositoryProvider).getCategories();
    final subCategoriesStream = ref.watch(adminRepositoryProvider).getSubCategories();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
      ),
      body: StreamBuilder(
        stream: categoriesStream,
        builder: (context, AsyncSnapshot<List<CategoryModel>> catSnap) {
          return StreamBuilder(
            stream: subCategoriesStream,
            builder: (context, AsyncSnapshot<List<SubCategoryModel>> subSnap) {
              return StreamBuilder(
                stream: productsStream,
                builder: (context, AsyncSnapshot<List<ProductModel>> prodSnap) {
                  if (catSnap.connectionState == ConnectionState.waiting || subSnap.connectionState == ConnectionState.waiting || prodSnap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final categories = catSnap.data ?? [];
                  final subCategories = subSnap.data ?? [];
                  final products = prodSnap.data ?? [];

                  if (products.isEmpty) {
                    return const Center(child: Text('No products found.'));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final prod = products[index];
                      final cat = categories.firstWhere((c) => c.id == prod.categoryId, orElse: () => CategoryModel(id: '', name: 'Unknown', imageUrl: '', createdAt: 0));
                      final sub = subCategories.firstWhere((s) => s.id == prod.subCategoryId, orElse: () => SubCategoryModel(id: '', parentCategoryId: '', name: 'Unknown', imageUrl: '', createdAt: 0));

                      return Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: prod.imageUrls.isNotEmpty
                              ? CachedNetworkImage(imageUrl: prod.imageUrls.first, width: 50, height: 50, fit: BoxFit.cover)
                              : const Icon(Icons.image, size: 50),
                          title: Text(prod.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('${cat.name} > ${sub.name}\n\$${prod.price} | Stock: ${prod.stockQuantity}'),
                          isThreeLine: true,
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _showAddEditDialog(categories, subCategories, prod),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (c) => AlertDialog(
                                      title: const Text('Delete Product'),
                                      content: const Text('Are you sure you want to delete this product?'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
                                        TextButton(
                                          onPressed: () async {
                                            await ref.read(adminRepositoryProvider).deleteProduct(prod.id);
                                            if (c.mounted) Navigator.pop(c);
                                          },
                                          child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: StreamBuilder(
        stream: categoriesStream,
        builder: (context, AsyncSnapshot<List<CategoryModel>> catSnap) {
          return StreamBuilder(
            stream: subCategoriesStream,
            builder: (context, AsyncSnapshot<List<SubCategoryModel>> subSnap) {
              final categories = catSnap.data ?? [];
              final subcategories = subSnap.data ?? [];

              return FloatingActionButton(
                onPressed: (categories.isEmpty || subcategories.isEmpty)
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add Categories and SubCategories first')));
                      }
                    : () => _showAddEditDialog(categories, subcategories),
                child: const Icon(Icons.add),
              );
            }
          );
        }
      ),
    );
  }
}

