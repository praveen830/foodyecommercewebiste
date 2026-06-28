import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../../config/api_config.dart';

class LocationData {
  final double latitude;
  final double longitude;
  final String address;
  final String city;
  final String state;
  final String country;

  LocationData({
    required this.latitude,
    required this.longitude,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
  });
}

class LocationService {
  Future<LocationData> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are permanently denied.');
    }

    Position position = await Geolocator.getCurrentPosition();
    return await reverseGeocode(position.latitude, position.longitude);
  }

  Future<LocationData> reverseGeocode(double latitude, double longitude) async {
    String address = 'Unknown Address';
    String city = 'Unknown City';
    String state = 'Unknown State';
    String country = 'Unknown Country';

    try {
      final token = ApiConfig.mapboxAccessToken;
      bool usedMapbox = false;
      
      // Attempt Mapbox first, since geocoding package fails on Web without native API
      if (token.isNotEmpty) {
        final url = Uri.parse('https://api.mapbox.com/search/geocode/v6/reverse?longitude=$longitude&latitude=$latitude&access_token=$token');
        final response = await http.get(url);
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          if (data['features'] != null && data['features'].isNotEmpty) {
            final feature = data['features'][0];
            final context = feature['properties']['context'];
            
            address = feature['properties']['name'] ?? 'Unknown Address';
            if (context != null) {
               city = context['place']?['name'] ?? 'Unknown City';
               state = context['region']?['name'] ?? 'Unknown State';
               country = context['country']?['name'] ?? 'Unknown Country';
            }
            usedMapbox = true;
          }
        }
      }

      // Fallback to standard geocoding
      if (!usedMapbox) {
        List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
        if (placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          address = '${place.street ?? ''} ${place.subLocality ?? ''}'.trim();
          if (address.isEmpty) address = 'Unknown Address';
          city = place.locality ?? 'Unknown City';
          state = place.administrativeArea ?? 'Unknown State';
          country = place.country ?? 'Unknown Country';
        }
      }
    } catch (e) {
      // Ignored
    }

    return LocationData(
      latitude: latitude,
      longitude: longitude,
      address: address,
      city: city,
      state: state,
      country: country,
    );
  }
}
