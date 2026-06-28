import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/cloudinary_service.dart';

class ImageUploadWidget extends StatefulWidget {
  final Function(String url) onImageUploaded;

  const ImageUploadWidget({super.key, required this.onImageUploaded});

  @override
  State<ImageUploadWidget> createState() => _ImageUploadWidgetState();
}

class _ImageUploadWidgetState extends State<ImageUploadWidget> {
  final ImagePicker _picker = ImagePicker();
  final CloudinaryService _cloudinary = CloudinaryService();
  bool _isUploading = false;

  Future<void> _pickAndUploadImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      setState(() => _isUploading = true);
      try {
        final url = await _cloudinary.uploadImage(image);
        if (url != null) {
          widget.onImageUploaded(url);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Image uploaded successfully!')),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      } finally {
        if (mounted) setState(() => _isUploading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isUploading
        ? const CircularProgressIndicator()
        : ElevatedButton.icon(
            onPressed: _pickAndUploadImage,
            icon: const Icon(Icons.cloud_upload_outlined),
            label: const Text('Upload Photo'),
          );
  }
}
