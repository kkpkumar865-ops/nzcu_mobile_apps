import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class GoogleMapWidget extends StatefulWidget {
  final LatLng initialPosition;
  final bool myLocationEnabled;
  final Function(GoogleMapController)? onMapCreated;
  final Set<Marker>? markers;
  final EdgeInsets? padding;
  final Set<Factory<OneSequenceGestureRecognizer>>? gestureRecognizers;

  const GoogleMapWidget({
    super.key,
    required this.initialPosition,
    this.myLocationEnabled = false,
    this.onMapCreated,
    this.markers,
    this.padding,
    this.gestureRecognizers,
  });

  @override
  State<GoogleMapWidget> createState() => _GoogleMapWidgetState();
}

class _GoogleMapWidgetState extends State<GoogleMapWidget> {
  GoogleMapController? mapController;

  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      padding: widget.padding ?? EdgeInsets.zero,
      initialCameraPosition: CameraPosition(
        target: widget.initialPosition,
        zoom: 14,
      ),
      myLocationEnabled: widget.myLocationEnabled,
      myLocationButtonEnabled: widget.myLocationEnabled,
      markers: widget.markers ?? {},
      buildingsEnabled: true,
      zoomControlsEnabled: false,
      // Allow map gestures inside scrollable containers like DraggableScrollableSheet
      gestureRecognizers:
          widget.gestureRecognizers ??
          {
            Factory<OneSequenceGestureRecognizer>(
              () => EagerGestureRecognizer(),
            ),
          },
      onMapCreated: (controller) {
        mapController = controller;
        if (widget.onMapCreated != null) {
          widget.onMapCreated!(controller);
        }
      },
    );
  }
}
