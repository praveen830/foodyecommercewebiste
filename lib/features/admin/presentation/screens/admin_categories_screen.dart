import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../data/admin_repository.dart';
import '../../data/models/category_model.dart';
import '../../../media/data/cloudinary_service.dart';

class AdminCategoriesScreen extends ConsumerStatefulWidget {
  const AdminCategoriesScreen({super.key});

  @override
  ConsumerState<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends ConsumerState<AdminCategoriesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  XFile? _selectedImage;
  bool _isLoading = false;

  void _showAddEditDialog([CategoryModel? category]) {
    _nameController.text = category?.name ?? '';
    _selectedImage = null;
    bool isUrlMode = false;
    final urlController = TextEditingController(text: category?.imageUrl ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 24,
                right: 24,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category == null ? 'Add Category' : 'Edit Category',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Category Name',
                          hintText: 'e.g., Pizza, Burgers...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          prefixIcon: const Icon(Icons.category_outlined),
                        ),
                        validator: (v) => v!.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ChoiceChip(
                            label: const Text('Local Image'),
                            selected: !isUrlMode,
                            onSelected: (val) {
                              if (val) setStateDialog(() => isUrlMode = false);
                            },
                            selectedColor: Colors.deepOrange.withOpacity(0.2),
                          ),
                          const SizedBox(width: 16),
                          ChoiceChip(
                            label: const Text('Image URL'),
                            selected: isUrlMode,
                            onSelected: (val) {
                              if (val) setStateDialog(() => isUrlMode = true);
                            },
                            selectedColor: Colors.deepOrange.withOpacity(0.2),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (isUrlMode)
                        TextFormField(
                          controller: urlController,
                          decoration: InputDecoration(
                            labelText: 'Image URL',
                            hintText: 'https://example.com/image.jpg',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            prefixIcon: const Icon(Icons.link),
                          ),
                          onChanged: (v) => setStateDialog(() {}),
                        )
                      else
                      Center(
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Container(
                              height: 120,
                              width: 120,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.grey.shade300, width: 2),
                                boxShadow: [
                                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                                  child: isUrlMode && urlController.text.isNotEmpty
                                      ? Image.network(
                                          urlController.text,
                                          fit: BoxFit.cover,
                                          errorBuilder: (context, error, stackTrace) => Icon(Icons.broken_image, size: 48, color: Colors.grey.shade400),
                                        )                                : _selectedImage != null
                                      ? (kIsWeb
                                          ? Image.network(_selectedImage!.path, fit: BoxFit.cover)
                                          : Image.file(File(_selectedImage!.path), fit: BoxFit.cover))
                                      : (category != null && category.imageUrl.isNotEmpty
                                          ? Image.network(category.imageUrl, fit: BoxFit.cover, errorBuilder: (c, e, s) => Icon(Icons.broken_image, size: 48, color: Colors.grey.shade400))
                                          : Icon(Icons.fastfood_outlined, size: 48, color: Colors.grey.shade400)),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: InkWell(
                                onTap: () async {
                                  final ImagePicker picker = ImagePicker();
                                  final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                                  if (image != null) {
                                    setStateDialog(() => _selectedImage = image);
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: Colors.deepOrange,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isUrlMode)
                        const Padding(
                          padding: EdgeInsets.only(top: 16),
                          child: Center(
                            child: Text(
                              'Image Preview',
                              style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w500),
                            ),
                          ),
                        )
                      else
                        const Padding(
                          padding: EdgeInsets.only(top: 16),
                          child: Center(
                            child: Text(
                              'Category Icon/Image',
                              style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                      const SizedBox(height: 32),
                      Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel', style: TextStyle(fontSize: 16)),
                            ),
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
                                elevation: 0,
                              ),
                              onPressed: _isLoading
                                  ? null
                                  : () async {
                                      if (!_formKey.currentState!.validate()) return;
                                      
                                      if (category == null && _selectedImage == null && (!isUrlMode || urlController.text.isEmpty)) {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select an image or provide a URL')));
                                        return;
                                      }

                                      setStateDialog(() => _isLoading = true);
                                      
                                      try {
                                        String imageUrl = category?.imageUrl ?? '';
                                        if (isUrlMode && urlController.text.isNotEmpty) {
                                          imageUrl = urlController.text.trim();
                                        } else if (!isUrlMode && _selectedImage != null) {
                                          final cloud = CloudinaryService();
                                          final uploadedUrl = await cloud.uploadImage(_selectedImage!);
                                          if (uploadedUrl != null) imageUrl = uploadedUrl;
                                        }

                                        final repo = ref.read(adminRepositoryProvider);
                                        if (category == null) {
                                          await repo.addCategory(CategoryModel(
                                            id: '',
                                            name: _nameController.text.trim(),
                                            imageUrl: imageUrl,
                                            createdAt: DateTime.now().millisecondsSinceEpoch,
                                          ));
                                        } else {
                                          await repo.updateCategory(CategoryModel(
                                            id: category.id,
                                            name: _nameController.text.trim(),
                                            imageUrl: imageUrl,
                                            createdAt: category.createdAt,
                                          ));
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
                              child: _isLoading 
                                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text('Save Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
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
    final categoriesStream = ref.watch(adminRepositoryProvider).getCategories();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: StreamBuilder<List<CategoryModel>>(
        stream: categoriesStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.deepOrange));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final categories = snapshot.data ?? [];
          if (categories.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.category_outlined, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('No categories found', style: TextStyle(fontSize: 20, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Text('Add some categories to organize your products.', style: TextStyle(color: Colors.grey.shade500)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, foregroundColor: Colors.white),
                    onPressed: () => _showAddEditDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add First Category'),
                  )
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 250,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.85,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final cat = categories[index];
              return Card(
                elevation: 3,
                shadowColor: Colors.black12,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _showAddEditDialog(cat),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Image.network(
                          cat.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: Colors.grey.shade200,
                            padding: const EdgeInsets.all(4),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.broken_image, size: 24, color: Colors.grey),
                                Text(
                                  'URL: ${cat.imageUrl}\nErr: $error',
                                  style: const TextStyle(fontSize: 8, color: Colors.red),
                                  textAlign: TextAlign.center,
                                  maxLines: 4,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                cat.name, 
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (c) => AlertDialog(
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                    title: const Text('Delete Category?'),
                                    content: Text('Are you sure you want to delete "${cat.name}"?'),
                                    actions: [
                                      TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                                        onPressed: () async {
                                          await ref.read(adminRepositoryProvider).deleteCategory(cat.id);
                                          if (c.mounted) Navigator.pop(c);
                                        },
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              child: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditDialog(),
        backgroundColor: Colors.deepOrange,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Category', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
