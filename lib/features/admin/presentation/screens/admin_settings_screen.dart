import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../data/admin_repository.dart';
import '../../data/models/store_settings_model.dart';
import '../../../media/data/cloudinary_service.dart';

class AdminSettingsScreen extends ConsumerStatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  ConsumerState<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends ConsumerState<AdminSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _contactController = TextEditingController();
  final _emailController = TextEditingController();
  final _whatsappController = TextEditingController();

  XFile? _selectedLogo;
  String _existingLogoUrl = '';
  bool _isLoading = false;
  bool _isInit = false;

  void _initFields(StoreSettingsModel? settings) {
    if (_isInit || settings == null) return;
    _nameController.text = settings.storeName;
    _descController.text = settings.storeDescription;
    _contactController.text = settings.contactNumber;
    _emailController.text = settings.email;
    _whatsappController.text = settings.whatsappNumber;
    _existingLogoUrl = settings.storeLogoUrl;
    _isInit = true;
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      String logoUrl = _existingLogoUrl;
      if (_selectedLogo != null) {
        final cloud = CloudinaryService();
        final uploadedUrl = await cloud.uploadImage(_selectedLogo!);
        if (uploadedUrl != null) logoUrl = uploadedUrl;
      }

      final repo = ref.read(adminRepositoryProvider);
      await repo.saveStoreSettings(StoreSettingsModel(
        storeName: _nameController.text.trim(),
        storeDescription: _descController.text.trim(),
        storeLogoUrl: logoUrl,
        contactNumber: _contactController.text.trim(),
        email: _emailController.text.trim(),
        whatsappNumber: _whatsappController.text.trim(),
      ));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings Saved Successfully')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsStream = ref.watch(adminRepositoryProvider).getStoreSettings();

    return Scaffold(
      appBar: AppBar(
        title: const Text('App Settings'),
      ),
      body: StreamBuilder<StoreSettingsModel?>(
        stream: settingsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !_isInit) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasData && !_isInit) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _initFields(snapshot.data);
              setState(() {});
            });
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Store Logo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 100, height: 100,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: _selectedLogo != null
                            ? Image.network(_selectedLogo!.path, fit: BoxFit.cover)
                            : _existingLogoUrl.isNotEmpty
                                ? CachedNetworkImage(imageUrl: _existingLogoUrl, fit: BoxFit.cover)
                                : const Icon(Icons.store, size: 50, color: Colors.grey),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.upload),
                        label: const Text('Change Logo'),
                        onPressed: () async {
                          final picker = ImagePicker();
                          final image = await picker.pickImage(source: ImageSource.gallery);
                          if (image != null) {
                            setState(() => _selectedLogo = image);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Store Name', border: OutlineInputBorder()),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descController,
                    maxLines: 3,
                    decoration: const InputDecoration(labelText: 'Store Description', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _contactController,
                    decoration: const InputDecoration(labelText: 'Contact Number', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email Address', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _whatsappController,
                    decoration: const InputDecoration(labelText: 'WhatsApp Number', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _isLoading ? null : _saveSettings,
                      child: _isLoading 
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Save Settings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

