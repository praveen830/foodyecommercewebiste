import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../location/data/location_service.dart';

class UserRepository {
  final FirebaseDatabase _db = FirebaseDatabase.instance;
  
  Future<void> saveUserUpload({
    required User user,
    required String photoUrl,
    required LocationData location,
  }) async {
    final userRef = _db.ref('users/${user.uid}');
    
    // Save user info and location in the requested structure
    await userRef.set({
      'uid': user.uid,
      'name': user.displayName ?? 'Unknown',
      'email': user.email ?? 'Unknown',
      'role': 'user', // Default role
      'profileImage': photoUrl,
      'location': {
        'latitude': location.latitude,
        'longitude': location.longitude,
        'address': location.address,
        'city': location.city,
        'state': location.state,
        'country': location.country,
      },
      'createdAt': ServerValue.timestamp,
      'updatedAt': ServerValue.timestamp,
      'emailVerified': user.emailVerified,
    });
  }
}
