import 'package:latlong2/latlong.dart';

class RoutePoint {
  final String id;
  final String tripId;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final double speed;     // km/h
  final double altitude;  // meters
  final double course;    // degrees

  const RoutePoint({
    required this.id,
    required this.tripId,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    required this.speed,
    this.altitude = 0,
    this.course = 0,
  });

  LatLng get latLng => LatLng(latitude, longitude);

  Map<String, dynamic> toMap() => {
        'id': id,
        'trip_id': tripId,
        'timestamp': timestamp.toIso8601String(),
        'latitude': latitude,
        'longitude': longitude,
        'speed': speed,
        'altitude': altitude,
        'course': course,
      };

  factory RoutePoint.fromMap(Map<String, dynamic> map) => RoutePoint(
        id: map['id'] as String,
        tripId: map['trip_id'] as String,
        timestamp: DateTime.parse(map['timestamp'] as String),
        latitude: (map['latitude'] as num).toDouble(),
        longitude: (map['longitude'] as num).toDouble(),
        speed: (map['speed'] as num).toDouble(),
        altitude: (map['altitude'] as num?)?.toDouble() ?? 0,
        course: (map['course'] as num?)?.toDouble() ?? 0,
      );
}
