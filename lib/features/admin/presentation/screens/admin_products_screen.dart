import 'dart:io';
import 'package:flutter/foundation.dart';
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
  final _imageUrlController = TextEditingController();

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

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            final filteredSubs = allSubCategories.where((s) => s.parentCategoryId == _selectedCategoryId).toList();
            if (!filteredSubs.any((s) => s.id == _selectedSubCategoryId)) {
              _selectedSubCategoryId = filteredSubs.isNotEmpty ? filteredSubs.first.id : null;
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20, right: 20, top: 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product == null ? 'Create New Product' : 'Edit Product Details',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.black87),
                      ),
                      const SizedBox(height: 24),
                      
                      if (categories.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red.shade100),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.warning_amber_rounded, color: Colors.red.shade700),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      'No Categories Found.\n\nPlease create a Category first.',
                                      style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(context),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade700, foregroundColor: Colors.white),
                                child: const Text('Add Category'),
                              )
                            ],
                          ),
                        )
                      else ...[
                        const Text('Classification', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.deepOrange)),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          value: _selectedCategoryId,
                          decoration: InputDecoration(
                            labelText: 'Category',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            prefixIcon: const Icon(Icons.category_outlined),
                          ),
                          items: categories.map((cat) => DropdownMenuItem(value: cat.id, child: Text(cat.name))).toList(),
                          onChanged: (val) {
                            setStateDialog(() {
                              _selectedCategoryId = val;
                              _selectedSubCategoryId = null;
                            });
                          },
                          validator: (v) => v == null ? 'Category required' : null,
                        ),
                        const SizedBox(height: 16),
                        if (_selectedCategoryId != null && filteredSubs.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.orange.shade200),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.warning_amber_rounded, color: Colors.orange.shade700),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'No Sub Categories Found.\n\nCreate a Sub Category first.',
                                        style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade700, foregroundColor: Colors.white),
                                  child: const Text('Add Sub Category'),
                                )
                              ],
                            ),
                          )
                        else
                          DropdownButtonFormField<String>(
                            value: _selectedSubCategoryId,
                            decoration: InputDecoration(
                              labelText: 'Sub Category',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              prefixIcon: const Icon(Icons.subdirectory_arrow_right),
                            ),
                            items: filteredSubs.map((sub) => DropdownMenuItem(value: sub.id, child: Text(sub.name))).toList(),
                            onChanged: (val) => setStateDialog(() => _selectedSubCategoryId = val),
                            validator: (v) => v == null ? 'Sub Category required' : null,
                          ),
                        const SizedBox(height: 24),
                        
                        // Disable the rest of the form if category & subcategory aren't selected
                        Opacity(
                          opacity: (_selectedCategoryId != null && _selectedSubCategoryId != null) ? 1.0 : 0.4,
                          child: IgnorePointer(
                            ignoring: _selectedCategoryId == null || _selectedSubCategoryId == null,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                        const Text('Basic Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.deepOrange)),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Product Name',
                            hintText: 'e.g., Fresh Organic Apples',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true, fillColor: Colors.grey.shade50,
                          ),
                          validator: (v) => v!.isEmpty ? 'Product name is required' : null,
                        ),
                        const Text('Product Images', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.deepOrange)),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            for (var url in _existingImages)
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: CachedNetworkImage(imageUrl: url, width: 90, height: 90, fit: BoxFit.cover),
                                  ),
                                  Positioned(
                                    right: 4, top: 4, 
                                    child: InkWell(
                                      onTap: () => setStateDialog(() => _existingImages.remove(url)), 
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                        child: const Icon(Icons.close, color: Colors.white, size: 16)
                                      )
                                    )
                                  ),
                                ],
                              ),
                            for (var file in _selectedImages)
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: kIsWeb 
                                      ? Image.network(file.path, width: 90, height: 90, fit: BoxFit.cover)
                                      : Image.file(File(file.path), width: 90, height: 90, fit: BoxFit.cover),
                                  ),
                                  Positioned(
                                    right: 4, top: 4, 
                                    child: InkWell(
                                      onTap: () => setStateDialog(() => _selectedImages.remove(file)), 
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                        child: const Icon(Icons.close, color: Colors.white, size: 16)
                                      )
                                    )
                                  ),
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
                                width: 90, height: 90, 
                                decoration: BoxDecoration(
                                  color: Colors.deepOrange.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.deepOrange.shade200, width: 2, style: BorderStyle.solid)
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_photo_alternate_outlined, color: Colors.deepOrange.shade400, size: 30),
                                    const SizedBox(height: 4),
                                    Text('Upload', style: TextStyle(color: Colors.deepOrange.shade700, fontSize: 12, fontWeight: FontWeight.bold))
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _imageUrlController,
                                decoration: InputDecoration(
                                  labelText: 'Or Paste Image URL', 
                                  prefixIcon: const Icon(Icons.link),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blueGrey,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: () {
                                if (_imageUrlController.text.isNotEmpty) {
                                  setStateDialog(() {
                                    _existingImages.add(_imageUrlController.text.trim());
                                    _imageUrlController.clear();
                                  });
                                }
                              },
                              icon: const Icon(Icons.add_link),
                              label: const Text('Add'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _descController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: 'Description',
                            alignLabelWithHint: true,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true, fillColor: Colors.grey.shade50,
                          ),
                        ),
                        const SizedBox(height: 24),

                        const Text('Pricing & Inventory', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.deepOrange)),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _priceController, 
                                decoration: InputDecoration(
                                  labelText: 'Price', 
                                  prefixIcon: const Icon(Icons.attach_money, size: 20),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ), 
                                keyboardType: TextInputType.number,
                                validator: (v) => v!.isEmpty ? 'Required' : null,
                              )
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _discountController, 
                                decoration: InputDecoration(
                                  labelText: 'Discount Price', 
                                  prefixIcon: const Icon(Icons.money_off, size: 20),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ), 
                                keyboardType: TextInputType.number
                              )
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _stockController, 
                                decoration: InputDecoration(
                                  labelText: 'Stock', 
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ), 
                                keyboardType: TextInputType.number,
                                validator: (v) => v!.isEmpty ? 'Required' : null,
                              )
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _brandController, 
                                decoration: InputDecoration(
                                  labelText: 'Brand', 
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                )
                              )
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _skuController, 
                          decoration: InputDecoration(
                            labelText: 'SKU', 
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          )
                        ),
                        const SizedBox(height: 24),

                        const Text('Visibility & Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.deepOrange)),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(12)
                          ),
                          child: Column(
                            children: [
                              SwitchListTile(
                                title: const Text('Available'),
                                value: _isAvailable, 
                                activeColor: Colors.deepOrange,
                                onChanged: (v) => setStateDialog(() => _isAvailable = v)
                              ),
                              const Divider(height: 1),
                              SwitchListTile(
                                title: const Text('Featured'),
                                value: _isFeatured, 
                                activeColor: Colors.deepOrange,
                                onChanged: (v) => setStateDialog(() => _isFeatured = v)
                              ),
                              const Divider(height: 1),
                              SwitchListTile(
                                title: const Text('Trending'),
                                value: _isTrending, 
                                activeColor: Colors.deepOrange,
                                onChanged: (v) => setStateDialog(() => _isTrending = v)
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                              ],
                            ),
                          ),
                        ),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                onPressed: () => Navigator.pop(context), 
                                child: const Text('Cancel', style: TextStyle(fontSize: 16))
                              )
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.deepOrange,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  elevation: 2,
                                ),
                                onPressed: _isLoading
                                    ? null
                                    : () async {
                                        if (!_formKey.currentState!.validate()) return;
                                        if (_existingImages.isEmpty && _selectedImages.isEmpty) {
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add at least one product image')));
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
                                            subCategoryId: _selectedSubCategoryId ?? '',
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
                                child: _isLoading ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Save Product', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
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

    return StreamBuilder(
      stream: categoriesStream,
      builder: (context, AsyncSnapshot<List<CategoryModel>> catSnap) {
        return StreamBuilder(
          stream: subCategoriesStream,
          builder: (context, AsyncSnapshot<List<SubCategoryModel>> subSnap) {
            return StreamBuilder(
              stream: productsStream,
              builder: (context, AsyncSnapshot<List<ProductModel>> prodSnap) {
                final isLoading = catSnap.connectionState == ConnectionState.waiting || 
                                  subSnap.connectionState == ConnectionState.waiting || 
                                  prodSnap.connectionState == ConnectionState.waiting;

                final categories = catSnap.data ?? [];
                final subCategories = subSnap.data ?? [];
                final products = prodSnap.data ?? [];

                return Scaffold(
                  appBar: AppBar(
                    title: const Text('Products'),
                  ),
                  body: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : products.isEmpty
                          ? const Center(child: Text('No products found.'))
                          : ListView.builder(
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
                                    subtitle: Text('${cat.name} > ${sub.name}\n₹${prod.price} | Stock: ${prod.stockQuantity}'),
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
                            ),
                  floatingActionButton: isLoading
                      ? const FloatingActionButton(
                          onPressed: null,
                          backgroundColor: Colors.grey,
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : FloatingActionButton.extended(
                          backgroundColor: Colors.deepOrange,
                          onPressed: () => _showAddEditDialog(categories, subCategories),
                          icon: const Icon(Icons.add, color: Colors.white),
                          label: const Text('Add Product', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                );
              },
            );
          },
        );
      },
    );
  }
}

