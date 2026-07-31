import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../data/admin_repository.dart';
import '../../data/models/hero_image_model.dart';
import '../../../media/data/cloudinary_service.dart';

class AdminHeroImagesScreen extends ConsumerStatefulWidget {
  const AdminHeroImagesScreen({super.key});

  @override
  ConsumerState<AdminHeroImagesScreen> createState() => _AdminHeroImagesScreenState();
}

class _AdminHeroImagesScreenState extends ConsumerState<AdminHeroImagesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _orderController = TextEditingController();
  XFile? _selectedImage;
  bool _isLoading = false;

  void _showAddEditDialog([HeroImageModel? hero]) {
    _selectedImage = null;
    _orderController.text = hero?.orderIndex.toString() ?? '0';
    bool isUrlMode = false;
    final urlController = TextEditingController(text: hero?.imageUrl ?? '');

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
                left: 20,
                right: 20,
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
                        hero == null ? 'Add Hero Image' : 'Edit Hero Image',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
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
                        ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: isUrlMode && urlController.text.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: urlController.text,
                                height: 150,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorWidget: (context, url, error) => Container(
                                  height: 150,
                                  width: double.infinity,
                                  color: Colors.grey.shade100,
                                  child: Icon(Icons.broken_image, size: 48, color: Colors.grey.shade400),
                                ),
                              )
                            : _selectedImage != null
                                ? (kIsWeb
                                    ? Image.network(_selectedImage!.path, height: 150, width: double.infinity, fit: BoxFit.cover)
                                    : Image.file(File(_selectedImage!.path), height: 150, width: double.infinity, fit: BoxFit.cover))
                                : (hero != null && hero.imageUrl.isNotEmpty
                                    ? CachedNetworkImage(imageUrl: hero.imageUrl, height: 150, width: double.infinity, fit: BoxFit.cover)
                                    : Container(
                                        height: 150,
                                        width: double.infinity,
                                        color: Colors.grey.shade100,
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.panorama_outlined, size: 48, color: Colors.grey.shade400),
                                            const SizedBox(height: 8),
                                            Text('No image selected', style: TextStyle(color: Colors.grey.shade500)),
                                            const SizedBox(height: 4),
                                            Text('Size must be 1920x1080 (16:9)', style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold, fontSize: 12)),
                                          ],
                                        ),
                                      )),
                      ),
                      const SizedBox(height: 16),
                      if (!isUrlMode)
                      Center(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Pick Image (16:9)'),
                          onPressed: () async {
                            final ImagePicker picker = ImagePicker();
                            final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                            if (image != null) {
                              setStateDialog(() => _selectedImage = image);
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _orderController,
                        decoration: InputDecoration(
                          labelText: 'Display Order',
                          hintText: 'e.g., 0 for first',
                          prefixIcon: const Icon(Icons.sort),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                        ),
                        keyboardType: TextInputType.number,
                        validator: (v) => v!.isEmpty ? 'Required' : null,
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
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                elevation: 0,
                              ),
                              onPressed: _isLoading
                                  ? null
                                  : () async {
                                      if (!_formKey.currentState!.validate()) return;
                                      if (hero == null && _selectedImage == null && (!isUrlMode || urlController.text.isEmpty)) {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select an image or provide a URL')));
                                        return;
                                      }

                                      setStateDialog(() => _isLoading = true);
                                      
                                      try {
                                        String imageUrl = hero?.imageUrl ?? '';
                                        if (isUrlMode && urlController.text.isNotEmpty) {
                                          imageUrl = urlController.text.trim();
                                        } else if (!isUrlMode && _selectedImage != null) {
                                          final cloud = CloudinaryService();
                                          final uploadedUrl = await cloud.uploadImage(_selectedImage!);
                                          if (uploadedUrl != null) imageUrl = uploadedUrl;
                                        }

                                        final repo = ref.read(adminRepositoryProvider);
                                        if (hero == null) {
                                          await repo.addHeroImage(HeroImageModel(
                                            id: '',
                                            imageUrl: imageUrl,
                                            orderIndex: int.tryParse(_orderController.text) ?? 0,
                                            createdAt: DateTime.now().millisecondsSinceEpoch,
                                          ));
                                        } else {
                                          await repo.updateHeroImage(HeroImageModel(
                                            id: hero.id,
                                            imageUrl: imageUrl,
                                            orderIndex: int.tryParse(_orderController.text) ?? 0,
                                            createdAt: hero.createdAt,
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
                                  : const Text('Save Hero Image', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
    final heroStream = ref.watch(adminRepositoryProvider).getHeroImages();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hero Images'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: StreamBuilder<List<HeroImageModel>>(
        stream: heroStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.deepOrange));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final heroes = snapshot.data ?? [];
          if (heroes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.panorama_horizontal_select_outlined, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('No hero images found', style: TextStyle(fontSize: 20, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Text('Add a hero image to highlight important items.', style: TextStyle(color: Colors.grey.shade500)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, foregroundColor: Colors.white),
                    onPressed: () => _showAddEditDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add First Hero'),
                  )
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: heroes.length,
            itemBuilder: (context, index) {
              final hero = heroes[index];
              return Card(
                elevation: 3,
                shadowColor: Colors.black12,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                margin: const EdgeInsets.only(bottom: 20),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Stack(
                      children: [
                        CachedNetworkImage(
                          imageUrl: hero.imageUrl,
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            height: 200,
                            color: Colors.grey.shade100,
                            child: const Center(child: CircularProgressIndicator(color: Colors.deepOrange)),
                          ),
                          errorWidget: (context, url, error) => Container(
                            height: 200,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.broken_image, size: 50, color: Colors.grey),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Order: ${hero.orderIndex}',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, color: Colors.blueAccent),
                            tooltip: 'Edit',
                            onPressed: () => _showAddEditDialog(hero),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            tooltip: 'Delete',
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (c) => AlertDialog(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  title: const Text('Delete Hero Image?'),
                                  content: const Text('This action cannot be undone. Are you sure you want to remove this image?'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                                      onPressed: () async {
                                        await ref.read(adminRepositoryProvider).deleteHeroImage(hero.id);
                                        if (c.mounted) Navigator.pop(c);
                                      },
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                            },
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
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditDialog(),
        backgroundColor: Colors.deepOrange,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add Hero', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
