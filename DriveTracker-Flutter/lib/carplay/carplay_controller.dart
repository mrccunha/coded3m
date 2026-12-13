import 'package:flutter/foundation.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';
import '../services/trip_manager.dart';

// Conditional import: real implementation on iOS, no-op stub on web/other.
import 'carplay_platform.dart'
    if (dart.library.html) 'carplay_platform_stub.dart';

class CarPlayController {
  static final CarPlayController _instance = CarPlayController._();
  factory CarPlayController() => _instance;
  CarPlayController._();

  Future<void> init() async {
    if (kIsWeb) return;
    if (defaultTargetPlatform != TargetPlatform.iOS) return;
    await initCarPlayPlatform(
      DatabaseService(),
      LocationService(),
      TripManager(),
    );
  }
}
