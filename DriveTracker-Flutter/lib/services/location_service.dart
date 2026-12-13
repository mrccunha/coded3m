import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class LocationService {
  static final LocationService _instance = LocationService._();
  factory LocationService() => _instance;
  LocationService._();

  final _controller = StreamController<Position>.broadcast();
  Stream<Position> get positionStream => _controller.stream;

  bool _tracking = false;
  StreamSubscription<Position>? _sub;

  double _currentSpeedKmh = 0;
  double get currentSpeedKmh => _currentSpeedKmh;

  final _speedNotifier = ValueNotifier<double>(0);
  ValueListenable<double> get speedListenable => _speedNotifier;

  Future<bool> requestPermission() async {
    // On web, the browser handles location permission via the Geolocation API.
    // geolocator's checkPermission/requestPermission on web may throw or return
    // LocationPermission.always without actually requesting — skip the guard.
    if (kIsWeb) return true;

    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.deniedForever) return false;
    return perm == LocationPermission.always ||
        perm == LocationPermission.whileInUse;
  }

  Future<void> startTracking() async {
    if (_tracking) return;
    final granted = await requestPermission();
    if (!granted) return;

    const settings = LocationSettings(
      accuracy: LocationAccuracy.bestForNavigation,
      distanceFilter: 5,
    );

    _sub = Geolocator.getPositionStream(locationSettings: settings).listen(
      (pos) {
        final kmh = pos.speed < 0 ? 0 : pos.speed * 3.6;
        _currentSpeedKmh = kmh.toDouble();
        _speedNotifier.value = _currentSpeedKmh;
        _controller.add(pos);
      },
      onError: (e) => debugPrint('Location error: $e'),
    );
    _tracking = true;
  }

  void stopTracking() {
    _sub?.cancel();
    _sub = null;
    _tracking = false;
    _currentSpeedKmh = 0;
    _speedNotifier.value = 0;
  }

  bool get isTracking => _tracking;
}
