import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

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
  MapboxMap? mapboxMap;
  bool _isDragging = false;

  _onMapCreated(MapboxMap mapboxMap) {
    this.mapboxMap = mapboxMap;
  }

  _onCameraChangeListener(CameraChangedEventData eventData) async {
    if (mapboxMap != null && widget.onMarkerDragged != null) {
      final cameraState = await mapboxMap!.getCameraState();
      widget.onMarkerDragged!(
        cameraState.center.coordinates.lat.toDouble(),
        cameraState.center.coordinates.lng.toDouble(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return Container(
        color: Colors.grey[200],
        child: const Center(
          child: Text(
            'Mapbox Map View\n(Map rendered on Mobile Devices)',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        MapWidget(
          key: const ValueKey('mapWidget'),
          onMapCreated: _onMapCreated,
          onCameraChangeListener: _onCameraChangeListener,
          cameraOptions: CameraOptions(
            center: Point(coordinates: Position(widget.longitude, widget.latitude)),
            zoom: 14.0,
          ),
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
