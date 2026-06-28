import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Application API and Service Configurations for Foody
class ApiConfig {
  // ---------------------------------------------------------
  // 1. FIREBASE CONFIGURATION
  // ---------------------------------------------------------
  static String get firebaseApiKey => dotenv.env['FIREBASE_API_KEY'] ?? '';
  static String get firebaseAuthDomain => dotenv.env['FIREBASE_AUTH_DOMAIN'] ?? '';
  static String get firebaseDatabaseURL => dotenv.env['FIREBASE_DATABASE_URL'] ?? '';
  static String get firebaseProjectId => dotenv.env['FIREBASE_PROJECT_ID'] ?? '';
  static String get firebaseStorageBucket => dotenv.env['FIREBASE_STORAGE_BUCKET'] ?? '';
  static String get firebaseMessagingSenderId => dotenv.env['FIREBASE_MESSAGING_SENDER_ID'] ?? '';
  static String get firebaseAppId => dotenv.env['FIREBASE_APP_ID'] ?? '';
  static String get firebaseWebClientId => dotenv.env['FIREBASE_WEB_CLIENT_ID'] ?? '';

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
  static String get cloudinaryCloudName => dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? '';
  static String get cloudinaryApiKey => dotenv.env['CLOUDINARY_API_KEY'] ?? '';
  static String get cloudinaryApiSecret => dotenv.env['CLOUDINARY_API_SECRET'] ?? '';
  static String get cloudinaryUploadPreset => dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? 'ml_default';
  static String get cloudinaryUrl => dotenv.env['CLOUDINARY_URL'] ?? '';

  // ---------------------------------------------------------
  // 3. MAPBOX CONFIGURATION
  // ---------------------------------------------------------
  static String get mapboxAccessToken => dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? '';
}
