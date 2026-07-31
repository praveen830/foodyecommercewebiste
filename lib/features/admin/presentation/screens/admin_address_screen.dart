import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../../data/admin_repository.dart';
import '../../data/models/address_model.dart';

class AdminAddressScreen extends ConsumerStatefulWidget {
  const AdminAddressScreen({super.key});

  @override
  ConsumerState<AdminAddressScreen> createState() => _AdminAddressScreenState();
}

class _AdminAddressScreenState extends ConsumerState<AdminAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();
  
  final _buildingController = TextEditingController();
  final _streetController = TextEditingController();
  final _areaController = TextEditingController();
  final _pincodeController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  
  final MapController _mapController = MapController();
  bool _isLoading = false;
  bool _isInit = false;
  LatLng _currentLocation = const LatLng(28.6139, 77.2090); // Default Delhi

  void _initFields(AddressModel? address) {
    if (_isInit || address == null) return;
    _latController.text = address.latitude.toString();
    _lngController.text = address.longitude.toString();
    
    _buildingController.text = address.buildingName ?? '';
    _streetController.text = address.streetName ?? '';
    _areaController.text = address.area ?? '';
    _pincodeController.text = address.pincode ?? '';
    _cityController.text = address.city ?? '';
    _stateController.text = address.state ?? '';
    
    _currentLocation = LatLng(address.latitude, address.longitude);
    _isInit = true;
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permissions are denied');
        }
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied');
      }

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      final newPoint = LatLng(position.latitude, position.longitude);
      
      setState(() {
        _currentLocation = newPoint;
        _latController.text = newPoint.latitude.toStringAsFixed(6);
        _lngController.text = newPoint.longitude.toStringAsFixed(6);
      });
      _mapController.move(newPoint, 15.0);
      
      await _reverseGeocode(newPoint.latitude, newPoint.longitude);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error getting location: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _reverseGeocode(double lat, double lng) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        setState(() {
          _streetController.text = place.street ?? '';
          _areaController.text = place.subLocality ?? place.locality ?? '';
          _pincodeController.text = place.postalCode ?? '';
          _cityController.text = place.locality ?? place.subAdministrativeArea ?? '';
          _stateController.text = place.administrativeArea ?? '';
        });
      }
    } catch (e) {
      // Ignore geocoding errors as it's just an auto-fill helper
    }
  }

  Future<void> _saveAddress() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final repo = ref.read(adminRepositoryProvider);
      
      final parts = [
        _buildingController.text.trim(),
        _streetController.text.trim(),
        _areaController.text.trim(),
        _cityController.text.trim(),
        _stateController.text.trim(),
        _pincodeController.text.trim()
      ].where((s) => s.isNotEmpty).toList();
      final fullAddress = parts.join(', ');

      await repo.saveStoreAddress(AddressModel(
        latitude: double.tryParse(_latController.text.trim()) ?? 0,
        longitude: double.tryParse(_lngController.text.trim()) ?? 0,
        fullAddress: fullAddress,
        buildingName: _buildingController.text.trim(),
        streetName: _streetController.text.trim(),
        area: _areaController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        pincode: _pincodeController.text.trim(),
      ));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Address Saved Successfully'),
          backgroundColor: Colors.green,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onMapTap(TapPosition tapPosition, LatLng point) {
    setState(() {
      _currentLocation = point;
      _latController.text = point.latitude.toStringAsFixed(6);
      _lngController.text = point.longitude.toStringAsFixed(6);
    });
  }

  @override
  Widget build(BuildContext context) {
    final addressStream = ref.watch(adminRepositoryProvider).getStoreAddress();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Store Address'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: StreamBuilder<AddressModel?>(
        stream: addressStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting && !_isInit) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasData && !_isInit) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _initFields(snapshot.data);
              setState(() {});
              _mapController.move(_currentLocation, 14.0);
            });
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Set Store Location',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.black87),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap on the map below to pinpoint your store\'s exact location. This helps customers find you easily.',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.4),
                  ),
                  const SizedBox(height: 24),
                  
                  // Map Card
                  Card(
                    elevation: 4,
                    shadowColor: Colors.black12,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          color: Colors.deepOrange.shade50,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.map_outlined, color: Colors.deepOrange.shade700),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Interactive Map',
                                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange.shade700),
                                  ),
                                ],
                              ),
                              TextButton.icon(
                                onPressed: _getCurrentLocation,
                                icon: const Icon(Icons.my_location, size: 18),
                                label: const Text('Current Location'),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.deepOrange.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 300,
                          child: FlutterMap(
                            mapController: _mapController,
                            options: MapOptions(
                              initialCenter: _currentLocation,
                              initialZoom: 14.0,
                              onTap: _onMapTap,
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.foody.admin',
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: _currentLocation,
                                    width: 60,
                                    height: 60,
                                    child: const Icon(
                                      Icons.location_on,
                                      color: Colors.deepOrange,
                                      size: 45,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Details Card
                  Card(
                    elevation: 4,
                    shadowColor: Colors.black12,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.edit_location_alt_outlined, color: Colors.deepOrange.shade700),
                              const SizedBox(width: 8),
                              Text(
                                'Address Details',
                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.deepOrange.shade700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _buildingController,
                                  decoration: InputDecoration(
                                    labelText: 'Building / Flat No.',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    filled: true, fillColor: Colors.grey.shade50,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _streetController,
                                  decoration: InputDecoration(
                                    labelText: 'Street Name',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    filled: true, fillColor: Colors.grey.shade50,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _areaController,
                                  decoration: InputDecoration(
                                    labelText: 'Area / Locality',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    filled: true, fillColor: Colors.grey.shade50,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _pincodeController,
                                  decoration: InputDecoration(
                                    labelText: 'Pincode / Zip',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    filled: true, fillColor: Colors.grey.shade50,
                                  ),
                                  keyboardType: TextInputType.number,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _cityController,
                                  decoration: InputDecoration(
                                    labelText: 'City',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    filled: true, fillColor: Colors.grey.shade50,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _stateController,
                                  decoration: InputDecoration(
                                    labelText: 'State',
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    filled: true, fillColor: Colors.grey.shade50,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          // Hidden Lat/Lng fields keep their data in the background
                          Visibility(
                            visible: false,
                            child: Row(
                              children: [
                                TextFormField(controller: _latController),
                                TextFormField(controller: _lngController),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 4,
                      shadowColor: Colors.deepOrange.withOpacity(0.5),
                    ),
                    onPressed: _isLoading ? null : _saveAddress,
                    icon: _isLoading ? const SizedBox() : const Icon(Icons.save_outlined),
                    label: _isLoading 
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Save Store Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
