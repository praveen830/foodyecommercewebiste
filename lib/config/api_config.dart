import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  // ---------------------------------------------------------
  // 1. FIREBASE CONFIGURATION
  // ---------------------------------------------------------
  static String get firebaseApiKey => "AIzaSyCG-9i-5YyXk2Dag0ow9XMVbcgyBuXNPP0";
  static String get firebaseAuthDomain => "foodymelo.firebaseapp.com";
  static String get firebaseDatabaseURL => "https://foodymelo-default-rtdb.firebaseio.com";
  static String get firebaseProjectId => "foodymelo";
  static String get firebaseStorageBucket => "foodymelo.firebasestorage.app";
  static String get firebaseMessagingSenderId => "976254096";
  static String get firebaseAppId => "1:976254096:web:e4992123789e25ce899415";
  static String get firebaseWebClientId => "976254096-eaerob166bq5eb4hfgqlngmq22tu6fsh.apps.googleusercontent.com";

  static Map<String, String> get firebaseOptions => {
        'apiKey': firebaseApiKey,
        'authDomain': firebaseAuthDomain,
        'databaseURL': firebaseDatabaseURL,
        'projectId': firebaseProjectId,
        'storageBucket': firebaseStorageBucket,
        'messagingSenderId': firebaseMessagingSenderId,
        'appId': firebaseAppId,
      };

  // ---------------------------------------------------------
  // 2. CLOUDINARY CONFIGURATION
  // ---------------------------------------------------------
  static String get cloudinaryCloudName => "dlyij8r4r";
  static String get cloudinaryApiKey => "918182371849232";
  static String get cloudinaryApiSecret => "PhR5tp2hTOF2FvYwNQq0qQGO0FI";
  static String get cloudinaryUploadPreset => "ml_default";
  static String get cloudinaryUrl => "cloudinary://918182371849232:PhR5tp2hTOF2FvYwNQq0qQGO0FI@dlyij8r4r";

  // ---------------------------------------------------------
  // 3. MAPBOX CONFIGURATION
  // ---------------------------------------------------------
  static String get mapboxAccessToken => dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? "";
}
