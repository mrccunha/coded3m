import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:sembast/sembast.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:sembast_web/sembast_web.dart';
import '../models/driver.dart';
import '../models/trip.dart';
import '../models/route_point.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._();
  factory DatabaseService() => _instance;
  DatabaseService._();

  Database? _db;

  final _driversStore = stringMapStoreFactory.store('drivers');
  final _tripsStore = stringMapStoreFactory.store('trips');
  final _pointsStore = stringMapStoreFactory.store('route_points');

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    if (kIsWeb) {
      // IndexedDB can be missing or blocked (private mode, sandboxed frames).
      // Fall back to an in-memory database so the screens still work.
      try {
        return await databaseFactoryWeb
            .openDatabase('drive_tracker.db')
            .timeout(const Duration(seconds: 5));
      } catch (e) {
        debugPrint('IndexedDB indisponível, usando banco em memória: $e');
        return databaseFactoryMemory.openDatabase('drive_tracker.db');
      }
    }
    // Native: use sembast_io with app documents directory
    // We import path_provider only on native via conditional import workaround
    return _openNativeDb();
  }

  Future<Database> _openNativeDb() async {
    // path_provider is not needed on web; this branch never runs there
    // ignore: depend_on_referenced_packages
    final factory = databaseFactoryIo;
    return factory.openDatabase('drive_tracker.sembast');
  }

  // MARK: - Drivers

  Future<void> insertDriver(Driver driver) async {
    final d = await db;
    await _driversStore.record(driver.id).put(d, _driverToStoreMap(driver));
  }

  Future<void> updateDriver(Driver driver) async {
    final d = await db;
    await _driversStore.record(driver.id).put(d, _driverToStoreMap(driver));
  }

  Future<void> deleteDriver(String id) async {
    final d = await db;
    // Cascade: delete all trips then points
    final trips = await getTripsByDriver(id);
    for (final t in trips) {
      await deleteTrip(t.id);
    }
    await _driversStore.record(id).delete(d);
  }

  Future<List<Driver>> getAllDrivers() async {
    final d = await db;
    final records =
        await _driversStore.find(d, finder: Finder(sortOrders: [SortOrder('name')]));

    // Enrich with totalKm and tripsCount
    final allTrips = await getAllTrips();
    return records.map((r) {
      final map = Map<String, dynamic>.from(r.value);
      map['id'] = r.key;
      final driverTrips = allTrips
          .where((t) => t.driverId == r.key && !t.isActive)
          .toList();
      map['total_km'] = driverTrips.fold<double>(0, (s, t) => s + t.totalKm);
      map['trips_count'] = driverTrips.length;
      // Decode photo bytes from base64 if stored
      if (map['photo_data'] != null) {
        map['photo_data'] = base64Decode(map['photo_data'] as String);
      }
      return Driver.fromMap(map);
    }).toList();
  }

  // MARK: - Trips

  Future<void> insertTrip(Trip trip) async {
    final d = await db;
    await _tripsStore.record(trip.id).put(d, _tripToStoreMap(trip));
  }

  Future<void> updateTrip(Trip trip) async {
    final d = await db;
    await _tripsStore.record(trip.id).put(d, _tripToStoreMap(trip));
  }

  Future<void> deleteTrip(String id) async {
    final d = await db;
    final points = await getRoutePoints(id);
    for (final p in points) {
      await _pointsStore.record(p.id).delete(d);
    }
    await _tripsStore.record(id).delete(d);
  }

  Future<Trip?> getActiveTrip() async {
    final d = await db;
    final record = await _tripsStore.findFirst(
      d,
      finder: Finder(filter: Filter.equals('is_active', 1)),
    );
    if (record == null) return null;
    final map = _tripFromRecord(record);
    // Add driver name
    final driverRec = await _driversStore.record(map['driver_id'] as String).get(d);
    if (driverRec != null) map['driver_name'] = driverRec['name'];
    return Trip.fromMap(map);
  }

  Future<List<Trip>> getAllTrips() async {
    final d = await db;
    final records = await _tripsStore.find(
      d,
      finder: Finder(sortOrders: [SortOrder('start_date', false)]),
    );
    return _enrichTripsWithDriverName(d, records);
  }

  Future<List<Trip>> getTripsByDriver(String driverId) async {
    final d = await db;
    final records = await _tripsStore.find(
      d,
      finder: Finder(
        filter: Filter.equals('driver_id', driverId),
        sortOrders: [SortOrder('start_date', false)],
      ),
    );
    return _enrichTripsWithDriverName(d, records);
  }

  // MARK: - Route Points

  Future<void> insertRoutePoint(RoutePoint point) async {
    final d = await db;
    await _pointsStore.record(point.id).put(d, point.toMap()..remove('id'));
  }

  Future<List<RoutePoint>> getRoutePoints(String tripId) async {
    final d = await db;
    final records = await _pointsStore.find(
      d,
      finder: Finder(
        filter: Filter.equals('trip_id', tripId),
        sortOrders: [SortOrder('timestamp')],
      ),
    );
    return records.map((r) {
      final map = Map<String, dynamic>.from(r.value);
      map['id'] = r.key;
      return RoutePoint.fromMap(map);
    }).toList();
  }

  // MARK: - Private helpers

  Map<String, dynamic> _driverToStoreMap(Driver driver) {
    final map = <String, dynamic>{
      'name': driver.name,
      'license_number': driver.licenseNumber,
      'license_category': driver.licenseCategory,
      'created_at': driver.createdAt.toIso8601String(),
      'photo_data': driver.photoData != null
          ? base64Encode(driver.photoData!)
          : null,
    };
    return map;
  }

  Map<String, dynamic> _tripToStoreMap(Trip trip) => {
        'driver_id': trip.driverId,
        'start_date': trip.startDate.toIso8601String(),
        'end_date': trip.endDate?.toIso8601String(),
        'total_km': trip.totalKm,
        'max_speed': trip.maxSpeed,
        'min_speed': trip.minSpeed,
        'max_speed_lat': trip.maxSpeedLat,
        'max_speed_lon': trip.maxSpeedLon,
        'min_speed_lat': trip.minSpeedLat,
        'min_speed_lon': trip.minSpeedLon,
        'is_active': trip.isActive ? 1 : 0,
      };

  Map<String, dynamic> _tripFromRecord(RecordSnapshot<String, Map<String, Object?>> r) {
    final map = Map<String, dynamic>.from(r.value);
    map['id'] = r.key;
    return map;
  }

  Future<List<Trip>> _enrichTripsWithDriverName(
    Database d,
    List<RecordSnapshot<String, Map<String, Object?>>> records,
  ) async {
    final trips = <Trip>[];
    for (final r in records) {
      final map = _tripFromRecord(r);
      final driverRec =
          await _driversStore.record(map['driver_id'] as String).get(d);
      if (driverRec != null) map['driver_name'] = driverRec['name'];
      trips.add(Trip.fromMap(map));
    }
    return trips;
  }
}
