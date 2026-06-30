import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapboxWidget extends StatefulWidget {
  final double latitude;
  final double longitude;
  final Function(double lat, double lng)? onMarkerDragged;

  const MapboxWidget({
    super.key,
    required this.latitude,
    required this.longitude,
    this.onMarkerDragged,
  });

  @override
  State<MapboxWidget> createState() => _MapboxWidgetState();
}

class _MapboxWidgetState extends State<MapboxWidget> {
  final MapController _mapController = MapController();
  late LatLng _currentLocation;

  @override
  void initState() {
    super.initState();
    _currentLocation = LatLng(widget.latitude, widget.longitude);
  }

  void _onPositionChanged(MapPosition position, bool hasGesture) {
    if (position.center != null) {
      if (widget.onMarkerDragged != null) {
        widget.onMarkerDragged!(
          position.center!.latitude,
          position.center!.longitude,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _currentLocation,
            initialZoom: 14.0,
            onPositionChanged: _onPositionChanged,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.foody.app',
            ),
          ],
        ),
        // A static marker in the center to indicate the current selected location
        const IgnorePointer(
          child: Icon(
            Icons.location_on,
            color: Colors.red,
            size: 40.0,
          ),
        ),
      ],
    );
  }
}
