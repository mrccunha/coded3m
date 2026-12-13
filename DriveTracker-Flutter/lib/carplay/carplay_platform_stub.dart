import '../services/database_service.dart';
import '../services/location_service.dart';
import '../services/trip_manager.dart';

Future<void> initCarPlayPlatform(
  DatabaseService db,
  LocationService location,
  TripManager tripMgr,
) async {
  // No-op on web and non-iOS platforms.
}
