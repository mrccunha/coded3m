import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../models/route_point.dart';
import '../../models/trip.dart';

class TripMapView extends StatelessWidget {
  final Trip trip;
  final List<RoutePoint> points;

  const TripMapView({super.key, required this.trip, required this.points});

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const Center(child: Text('Sem pontos de rota'));
    }

    final coords = points.map((p) => p.latLng).toList();
    final center = _boundsCenter(coords);

    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 13,
        interactionOptions: const InteractionOptions(),
      ),
      children: [
        // Base tile layer
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.drivetracker.app',
        ),
        // Route polyline
        PolylineLayer(
          polylines: [
            Polyline(
              points: coords,
              strokeWidth: 4,
              color: Colors.blue,
            ),
          ],
        ),
        // Markers
        MarkerLayer(
          markers: _buildMarkers(context),
        ),
      ],
    );
  }

  List<Marker> _buildMarkers(BuildContext context) {
    final markers = <Marker>[];

    // Start
    if (points.isNotEmpty) {
      markers.add(_marker(
          points.first.latLng, Icons.play_arrow, Colors.blue, 'Início'));
    }
    // End
    if (points.length > 1 && !trip.isActive) {
      markers.add(
          _marker(points.last.latLng, Icons.stop, Colors.grey, 'Fim'));
    }
    // Max speed
    if (trip.maxSpeed > 0) {
      markers.add(_marker(
          LatLng(trip.maxSpeedLat, trip.maxSpeedLon),
          Icons.arrow_upward,
          Colors.red,
          '${trip.maxSpeed.toStringAsFixed(0)} km/h'));
    }
    // Min speed
    if (trip.safeMinSpeed > 0) {
      markers.add(_marker(
          LatLng(trip.minSpeedLat, trip.minSpeedLon),
          Icons.arrow_downward,
          Colors.green,
          '${trip.safeMinSpeed.toStringAsFixed(0)} km/h'));
    }
    return markers;
  }

  Marker _marker(
      LatLng pos, IconData icon, Color color, String tooltip) {
    return Marker(
      point: pos,
      width: 36,
      height: 36,
      child: Tooltip(
        message: tooltip,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  LatLng _boundsCenter(List<LatLng> coords) {
    if (coords.isEmpty) return const LatLng(0, 0);
    final lat = coords.map((c) => c.latitude);
    final lon = coords.map((c) => c.longitude);
    return LatLng(
      (lat.reduce((a, b) => a + b) / lat.length),
      (lon.reduce((a, b) => a + b) / lon.length),
    );
  }
}
