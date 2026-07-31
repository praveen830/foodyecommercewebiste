import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../data/admin_repository.dart';
import '../../data/models/category_model.dart';
import '../../data/models/subcategory_model.dart';
import '../../../media/data/cloudinary_service.dart';

class AdminSubCategoriesScreen extends ConsumerStatefulWidget {
  const AdminSubCategoriesScreen({super.key});

  @override
  ConsumerState<AdminSubCategoriesScreen> createState() => _AdminSubCategoriesScreenState();
}

class _AdminSubCategoriesScreenState extends ConsumerState<AdminSubCategoriesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String? _selectedCategoryId;
  XFile? _selectedImage;
  bool _isLoading = false;

  void _showAddEditDialog(List<CategoryModel> categories, [SubCategoryModel? subCategory]) {
    _nameController.text = subCategory?.name ?? '';
    _selectedCategoryId = subCategory?.parentCategoryId;
    if (_selectedCategoryId == null && categories.isNotEmpty) {
      _selectedCategoryId = categories.first.id;
    }
    _selectedImage = null;
    bool isUrlMode = false;
    final urlController = TextEditingController(text: subCategory?.imageUrl ?? '');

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
                        subCategory == null ? 'Add Sub Category' : 'Edit Sub Category',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 24),
                      DropdownButtonFormField<String>(
                        value: _selectedCategoryId,
                        decoration: InputDecoration(
                          labelText: 'Parent Category',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          prefixIcon: const Icon(Icons.account_tree_outlined),
                        ),
                        items: categories.map((cat) {
                          return DropdownMenuItem(
                            value: cat.id,
                            child: Text(cat.name),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setStateDialog(() => _selectedCategoryId = val);
                        },
                        validator: (v) => v == null ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Sub Category Name',
                          hintText: 'e.g., Spicy Pizza...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          prefixIcon: const Icon(Icons.list_alt),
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
                                  ? CachedNetworkImage(
                                      imageUrl: urlController.text,
                                      fit: BoxFit.cover,
                                      errorWidget: (context, url, error) => Icon(Icons.broken_image, size: 48, color: Colors.grey.shade400),
                                    )
                                  : _selectedImage != null
                                      ? (kIsWeb
                                          ? Image.network(_selectedImage!.path, fit: BoxFit.cover)
                                          : Image.file(File(_selectedImage!.path), fit: BoxFit.cover))
                                      : (subCategory != null && subCategory.imageUrl.isNotEmpty
                                          ? CachedNetworkImage(imageUrl: subCategory.imageUrl, fit: BoxFit.cover)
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
                              'Sub Category Image',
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
                                      
                                      if (subCategory == null && _selectedImage == null && (!isUrlMode || urlController.text.isEmpty)) {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select an image or provide a URL')));
                                        return;
                                      }

                                      setStateDialog(() => _isLoading = true);
                                      
                                      try {
                                        String imageUrl = subCategory?.imageUrl ?? '';
                                        if (isUrlMode && urlController.text.isNotEmpty) {
                                          imageUrl = urlController.text.trim();
                                        } else if (!isUrlMode && _selectedImage != null) {
                                          final cloud = CloudinaryService();
                                          final uploadedUrl = await cloud.uploadImage(_selectedImage!);
                                          if (uploadedUrl != null) imageUrl = uploadedUrl;
                                        }

                                        final repo = ref.read(adminRepositoryProvider);
                                        if (subCategory == null) {
                                          await repo.addSubCategory(SubCategoryModel(
                                            id: '',
                                            parentCategoryId: _selectedCategoryId!,
                                            name: _nameController.text.trim(),
                                            imageUrl: imageUrl,
                                            createdAt: DateTime.now().millisecondsSinceEpoch,
                                          ));
                                        } else {
                                          await repo.updateSubCategory(SubCategoryModel(
                                            id: subCategory.id,
                                            parentCategoryId: _selectedCategoryId!,
                                            name: _nameController.text.trim(),
                                            imageUrl: imageUrl,
                                            createdAt: subCategory.createdAt,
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
                                  : const Text('Save Sub Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
    final subCategoriesStream = ref.watch(adminRepositoryProvider).getSubCategories();
    final categoriesStream = ref.watch(adminRepositoryProvider).getCategories();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sub Categories'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: StreamBuilder<List<CategoryModel>>(
        stream: categoriesStream,
        builder: (context, catSnapshot) {
          if (catSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.deepOrange));
          }
          final categories = catSnapshot.data ?? [];

          return StreamBuilder<List<SubCategoryModel>>(
            stream: subCategoriesStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.deepOrange));
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }

              final subCategories = snapshot.data ?? [];
              if (subCategories.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.list_alt, size: 80, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text('No sub categories found', style: TextStyle(fontSize: 20, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Text('Create sub categories to group your items better.', style: TextStyle(color: Colors.grey.shade500)),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, foregroundColor: Colors.white),
                        onPressed: categories.isEmpty
                            ? () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add a Parent Category first')))
                            : () => _showAddEditDialog(categories),
                        icon: const Icon(Icons.add),
                        label: const Text('Add First Sub Category'),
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
                itemCount: subCategories.length,
                itemBuilder: (context, index) {
                  final sub = subCategories[index];
                  final parentCat = categories.firstWhere(
                    (c) => c.id == sub.parentCategoryId, 
                    orElse: () => CategoryModel(id: '', name: 'Unknown', imageUrl: '', createdAt: 0)
                  );

                  return Card(
                    elevation: 3,
                    shadowColor: Colors.black12,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _showAddEditDialog(categories, sub),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: CachedNetworkImage(
                              imageUrl: sub.imageUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey.shade100,
                                child: const Center(child: CircularProgressIndicator(color: Colors.deepOrange)),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey.shade200,
                                child: const Icon(Icons.broken_image, size: 40, color: Colors.grey),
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
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        sub.name, 
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        parentCat.name,
                                        style: TextStyle(fontSize: 12, color: Colors.deepOrange.shade400, fontWeight: FontWeight.w500),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder: (c) => AlertDialog(
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                        title: const Text('Delete Sub Category?'),
                                        content: Text('Are you sure you want to delete "${sub.name}"?'),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                                            onPressed: () async {
                                              await ref.read(adminRepositoryProvider).deleteSubCategory(sub.id);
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
          );
        },
      ),
      floatingActionButton: StreamBuilder<List<CategoryModel>>(
        stream: categoriesStream,
        builder: (context, snapshot) {
          final categories = snapshot.data ?? [];
          return FloatingActionButton.extended(
            onPressed: categories.isEmpty
                ? () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please add a category first')));
                  }
                : () => _showAddEditDialog(categories),
            backgroundColor: Colors.deepOrange,
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('Add Sub Category', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          );
        }
      ),
    );
  }
}
