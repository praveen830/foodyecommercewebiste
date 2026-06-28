import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../../../config/api_config.dart';

class CloudinaryService {
  Future<String?> uploadImage(XFile file) async {
    final cloudName = ApiConfig.cloudinaryCloudName;
    final uploadPreset = ApiConfig.cloudinaryUploadPreset;
    
    if (cloudName.isEmpty || uploadPreset.isEmpty) {
      throw Exception('Cloudinary configuration is missing in .env');
    }

    final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
    
    // Web safe upload using bytes instead of dart:io File path
    final bytes = await file.readAsBytes();
    final request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: file.name));

    final response = await request.send();
    final responseData = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(responseData);
      return jsonResponse['secure_url'] as String?;
    } else {
      throw Exception('Failed to upload image: ${response.statusCode} - $responseData');
    }
  }
}
