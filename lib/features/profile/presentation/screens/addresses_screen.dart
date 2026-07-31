import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../location/data/location_service.dart';
import '../../../location/presentation/widgets/mapbox_widget.dart';
import '../providers/address_provider.dart';

class AddressesScreen extends ConsumerStatefulWidget {
  const AddressesScreen({super.key});

  @override
  ConsumerState<AddressesScreen> createState() => _AddressesScreenState();
}

class _AddressesScreenState extends ConsumerState<AddressesScreen> {
  final LocationService _locationService = LocationService();
  LocationData? _locationData;
  bool _isLoadingLocation = false;
  
  final TextEditingController _addressController = TextEditingController();

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  void _saveManualAddress() {
    if (_addressController.text.trim().isNotEmpty) {
      ref.read(addressProvider.notifier).addAddress(_addressController.text.trim());
      setState(() {
        _addressController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Address saved!')),
      );
    }
  }

  Future<void> _fetchLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      final loc = await _locationService.getCurrentLocation();
      if (mounted) {
        setState(() {
          _locationData = loc;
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

  void _saveCurrentLocation() {
    if (_locationData != null) {
      ref.read(addressProvider.notifier).addAddress(_locationData!.address);
      setState(() {
        _locationData = null; // reset
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Address saved!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final addressState = ref.watch(addressProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Addresses'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Saved Addresses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...addressState.savedAddresses.map((address) => Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: address == addressState.selectedAddress 
                    ? const BorderSide(color: Colors.deepOrange, width: 2) 
                    : BorderSide.none,
              ),
              child: ListTile(
                onTap: () {
                  ref.read(addressProvider.notifier).selectAddress(address);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Location updated!')),
                  );
                },
                leading: const Icon(Icons.location_on, color: Colors.deepOrange),
                title: Text(address),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                    ref.read(addressProvider.notifier).removeAddress(address);
                  },
                ),
              ),
            )),
            
            const SizedBox(height: 32),
            const Text('Add New Address', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            
            if (_locationData == null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ElevatedButton.icon(
                    onPressed: _isLoadingLocation ? null : _fetchLocation,
                    icon: _isLoadingLocation 
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.deepOrange, strokeWidth: 2))
                        : const Icon(Icons.my_location),
                    label: const Text('Use Current Location'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).cardColor,
                      foregroundColor: Colors.deepOrange,
                      side: const BorderSide(color: Colors.deepOrange),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Or enter address manually:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _addressController,
                    decoration: InputDecoration(
                      hintText: 'e.g., 456 Elm St, City',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.check_circle, color: Colors.deepOrange),
                        onPressed: _saveManualAddress,
                      ),
                    ),
                    onSubmitted: (_) => _saveManualAddress(),
                  ),
                ],
              )
            else
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Selected Address:', style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Text(_locationData!.address, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      SizedBox(
                        height: 200,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: MapboxWidget(
                            latitude: _locationData!.latitude,
                            longitude: _locationData!.longitude,
                            onMarkerDragged: (lat, lng) async {
                              final updatedLoc = await _locationService.reverseGeocode(lat, lng);
                              setState(() {
                                _locationData = updatedLoc;
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _saveCurrentLocation,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepOrange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text('Save Address'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
