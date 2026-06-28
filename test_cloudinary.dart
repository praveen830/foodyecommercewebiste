import 'package:http/http.dart' as http;
import 'dart:convert';

void main() async {
  print("Testing Cloudinary Endpoints...");

  final cloudName = "dlyij8r4r";
  final apiKey = "918182371849232";
  final apiSecret = "PhR5tp2hTOF2FvYwNQq0qQGO0FI";
  final uploadPreset = "ml_default";

  // 1. Test image upload endpoint (POST)
  try {
    final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
    final response = await http.post(url, body: {'upload_preset': uploadPreset});
    print("Upload Endpoint Status: ${response.statusCode}");
    print("Upload Endpoint Body: ${response.body}");
  } catch (e) {
    print("Upload Endpoint Exception: $e");
  }

  // 2. Test CDN sample image endpoint (GET)
  try {
    final url = Uri.parse('https://res.cloudinary.com/$cloudName/image/upload/sample.jpg');
    final response = await http.get(url);
    print("CDN Sample Status: ${response.statusCode}");
    print("CDN Sample Content-Type: ${response.headers['content-type']}");
  } catch (e) {
    print("CDN Sample Exception: $e");
  }

  // 3. Test basic auth ping (GET)
  try {
    final basicAuth = 'Basic ' + base64Encode(utf8.encode('$apiKey:$apiSecret'));
    final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/ping');
    final response = await http.get(url, headers: {'Authorization': basicAuth});
    print("Basic Auth Ping Status: ${response.statusCode}");
    print("Basic Auth Ping Body: ${response.body}");
  } catch (e) {
    print("Basic Auth Ping Exception: $e");
  }
}
