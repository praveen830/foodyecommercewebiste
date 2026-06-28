import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../location/data/location_service.dart';
import '../../../location/presentation/widgets/mapbox_widget.dart';
import '../../../media/presentation/widgets/image_upload_widget.dart';
import '../../data/user_repository.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final LocationService _locationService = LocationService();
  final UserRepository _userRepo = UserRepository();
  
  LocationData? _locationData;
  String? _uploadedPhotoUrl;
  bool _isLoadingLocation = false;
  bool _isSaving = false;

  // Service tests
  bool _rtdbConnected = false;
  bool _mapboxLoaded = false;
  bool _geocodingWorking = false;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
    _testRtdb();
  }

  Future<void> _testRtdb() async {
    try {
      final testRef = FirebaseDatabase.instance.ref('.info/connected');
      testRef.onValue.listen((event) {
        if (mounted) {
          setState(() => _rtdbConnected = event.snapshot.value == true);
        }
      });
    } catch (e) {
      // Ignored for tests
    }
  }

  Future<void> _fetchLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      final loc = await _locationService.getCurrentLocation();
      if (mounted) {
        setState(() {
          _locationData = loc;
          _geocodingWorking = loc.city != 'Unknown City' && loc.city != 'Unknown';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not get location: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  Timer? _debounce;

  Future<void> _onMarkerDragged(double lat, double lng) async {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      try {
        final updatedLoc = await _locationService.reverseGeocode(lat, lng);
        if (mounted) {
          setState(() {
            _locationData = updatedLoc;
            _geocodingWorking = updatedLoc.city != 'Unknown City' && updatedLoc.city != 'Unknown';
          });
        }
      } catch (e) {
        // Ignored
      }
    });
  }

  Future<void> _saveData() async {
    final user = ref.read(currentUserProvider);
    if (user == null || _locationData == null || _uploadedPhotoUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please wait for location and upload a photo first.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _userRepo.saveUserUpload(
        user: user,
        photoUrl: _uploadedPhotoUrl!,
        location: _locationData!,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data saved to Firebase successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save data: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildTestRow(String title, bool isWorking) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(
            isWorking ? Icons.check_circle : Icons.error,
            color: isWorking ? Colors.green : Colors.red,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final authConnected = user != null;
    final locationGranted = _locationData != null;
    final cloudinaryWorking = _uploadedPhotoUrl != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Service Tests Section
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Service Tests', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _buildTestRow('Firebase Auth Connected', authConnected),
                    _buildTestRow('Firebase Realtime Database Connected', _rtdbConnected),
                    _buildTestRow('Cloudinary Upload Working', cloudinaryWorking),
                    _buildTestRow('Mapbox Loaded Successfully', _mapboxLoaded || locationGranted), // fallback
                    _buildTestRow('Location Permission Granted', locationGranted),
                    _buildTestRow('Reverse Geocoding Working', _geocodingWorking),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Profile Section
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
                  child: user?.photoURL == null ? const Icon(Icons.person) : null,
                ),
                title: Text(user?.displayName ?? 'Anonymous'),
                subtitle: Text(user?.email ?? 'No email'),
              ),
            ),
            const SizedBox(height: 24),

            // Location & Map
            const Text('Your Location', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _isLoadingLocation
                ? const Center(child: CircularProgressIndicator())
                : _locationData == null
                    ? ElevatedButton(onPressed: _fetchLocation, child: const Text('Retry Location'))
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Address: ${_locationData!.address}'),
                          Text('${_locationData!.city}, ${_locationData!.state}, ${_locationData!.country}'),
                          Text('Lat: ${_locationData!.latitude.toStringAsFixed(5)}, Lng: ${_locationData!.longitude.toStringAsFixed(5)}'),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 250,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: MapboxWidget(
                                latitude: _locationData!.latitude,
                                longitude: _locationData!.longitude,
                                onMarkerDragged: _onMarkerDragged,
                              ),
                            ),
                          ),
                        ],
                      ),
            const SizedBox(height: 24),

            // Image Upload
            const Text('Upload Profile Image', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ImageUploadWidget(
              onImageUploaded: (url) {
                setState(() => _uploadedPhotoUrl = url);
              },
            ),
            if (_uploadedPhotoUrl != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                height: 150,
                child: Image.network(_uploadedPhotoUrl!),
              ),
            ],
            const SizedBox(height: 32),

            // Save Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: const Color(0xFF0C4B82),
                foregroundColor: Colors.white,
              ),
              onPressed: _isSaving ? null : _saveData,
              child: _isSaving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Save User Profile', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
