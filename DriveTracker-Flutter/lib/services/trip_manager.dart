import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:uuid/uuid.dart';
import '../models/driver.dart';
import '../models/trip.dart';
import '../models/route_point.dart';
import 'database_service.dart';
import 'location_service.dart';

class TripManager extends ChangeNotifier {
  static final TripManager _instance = TripManager._();
  factory TripManager() => _instance;
  TripManager._() {
    _init();
  }

  final _db = DatabaseService();
  final _location = LocationService();

  Trip? _activeTrip;
  Driver? _activeDriver;
  Trip? get activeTrip => _activeTrip;
  Driver? get activeDriver => _activeDriver;

  double _accumulatedMeters = 0;
  Position? _lastPosition;
  DateTime _lastRecordedTime = DateTime.fromMillisecondsSinceEpoch(0);
  Position? _lastRecordedPosition;

  StreamSubscription<Position>? _locationSub;

  static const double _movingThresholdKmh = 3.0;
  static const double _maxJumpMeters = 500;
  static const double _minRecordMeters = 10;
  static const Duration _minRecordInterval = Duration(seconds: 5);

  Future<void> _init() async {
    final trip = await _db.getActiveTrip();
    if (trip != null) {
      _activeTrip = trip;
      _accumulatedMeters = trip.totalKm * 1000;
      await _location.startTracking();
      _subscribe();
      notifyListeners();
    }
  }

  Future<void> startTrip(Driver driver) async {
    final id = const Uuid().v4();
    final trip = Trip(
      id: id,
      driverId: driver.id,
      driverName: driver.name,
      startDate: DateTime.now(),
    );
    await _db.insertTrip(trip);
    _activeTrip = trip;
    _activeDriver = driver;
    _accumulatedMeters = 0;
    _lastPosition = null;

    await _location.startTracking();
    _subscribe();
    notifyListeners();
  }

  Future<void> stopTrip() async {
    if (_activeTrip == null) return;

    _locationSub?.cancel();
    _locationSub = null;
    _location.stopTracking();

    final finished = _activeTrip!.copyWith(
      isActive: false,
      endDate: DateTime.now(),
      minSpeed: _activeTrip!.minSpeed >= double.maxFinite
          ? 0
          : _activeTrip!.minSpeed,
    );
    await _db.updateTrip(finished);

    _activeTrip = null;
    _activeDriver = null;
    _accumulatedMeters = 0;
    _lastPosition = null;
    notifyListeners();
  }

  void _subscribe() {
    _locationSub?.cancel();
    _locationSub = _location.positionStream.listen(_processPosition);
  }

  Future<void> _processPosition(Position pos) async {
    if (_activeTrip == null) return;

    final speedKmh = pos.speed < 0 ? 0.0 : pos.speed * 3.6;

    // Accumulate distance
    if (_lastPosition != null) {
      final delta = Geolocator.distanceBetween(
        _lastPosition!.latitude,
        _lastPosition!.longitude,
        pos.latitude,
        pos.longitude,
      );
      if (delta > 0 && delta < _maxJumpMeters) {
        _accumulatedMeters += delta;
      }
    }
    _lastPosition = pos;

    var updated = _activeTrip!.copyWith(
      totalKm: _accumulatedMeters / 1000,
    );

    // Max speed
    if (speedKmh > updated.maxSpeed) {
      updated = updated.copyWith(
        maxSpeed: speedKmh,
        maxSpeedLat: pos.latitude,
        maxSpeedLon: pos.longitude,
      );
    }

    // Min speed (only while moving)
    if (speedKmh >= _movingThresholdKmh && speedKmh < updated.minSpeed) {
      updated = updated.copyWith(
        minSpeed: speedKmh,
        minSpeedLat: pos.latitude,
        minSpeedLon: pos.longitude,
      );
    }

    _activeTrip = updated;
    await _db.updateTrip(updated);

    // Record route point
    if (_shouldRecord(pos)) {
      final point = RoutePoint(
        id: const Uuid().v4(),
        tripId: updated.id,
        timestamp: pos.timestamp,
        latitude: pos.latitude,
        longitude: pos.longitude,
        speed: speedKmh,
        altitude: pos.altitude,
        course: pos.heading,
      );
      await _db.insertRoutePoint(point);
      _lastRecordedPosition = pos;
      _lastRecordedTime = pos.timestamp;
    }

    notifyListeners();
  }

  bool _shouldRecord(Position pos) {
    final timeDelta = pos.timestamp.difference(_lastRecordedTime);
    if (timeDelta >= _minRecordInterval) return true;
    if (_lastRecordedPosition != null) {
      final dist = Geolocator.distanceBetween(
        _lastRecordedPosition!.latitude,
        _lastRecordedPosition!.longitude,
        pos.latitude,
        pos.longitude,
      );
      if (dist >= _minRecordMeters) return true;
    }
    return false;
  }
}
