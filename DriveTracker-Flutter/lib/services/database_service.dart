import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/driver.dart';
import '../models/trip.dart';
import '../models/route_point.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._();
  factory DatabaseService() => _instance;
  DatabaseService._();

  Database? _db;

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'drive_tracker.db'),
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE drivers (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        license_number TEXT NOT NULL,
        license_category TEXT NOT NULL DEFAULT 'B',
        photo_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE trips (
        id TEXT PRIMARY KEY,
        driver_id TEXT NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT,
        total_km REAL NOT NULL DEFAULT 0,
        max_speed REAL NOT NULL DEFAULT 0,
        min_speed REAL NOT NULL DEFAULT 999999,
        max_speed_lat REAL NOT NULL DEFAULT 0,
        max_speed_lon REAL NOT NULL DEFAULT 0,
        min_speed_lat REAL NOT NULL DEFAULT 0,
        min_speed_lon REAL NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (driver_id) REFERENCES drivers(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE route_points (
        id TEXT PRIMARY KEY,
        trip_id TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        speed REAL NOT NULL,
        altitude REAL NOT NULL DEFAULT 0,
        course REAL NOT NULL DEFAULT 0,
        FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('CREATE INDEX idx_trips_driver ON trips(driver_id)');
    await db.execute('CREATE INDEX idx_points_trip ON route_points(trip_id)');
  }

  // MARK: - Drivers

  Future<void> insertDriver(Driver driver) async {
    final d = await db;
    await d.insert('drivers', driver.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateDriver(Driver driver) async {
    final d = await db;
    await d.update('drivers', driver.toMap(),
        where: 'id = ?', whereArgs: [driver.id]);
  }

  Future<void> deleteDriver(String id) async {
    final d = await db;
    await d.delete('drivers', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Driver>> getAllDrivers() async {
    final d = await db;
    final rows = await d.rawQuery('''
      SELECT
        drivers.*,
        COALESCE(SUM(trips.total_km), 0) AS total_km,
        COUNT(trips.id) AS trips_count
      FROM drivers
      LEFT JOIN trips ON trips.driver_id = drivers.id AND trips.is_active = 0
      GROUP BY drivers.id
      ORDER BY drivers.name ASC
    ''');
    return rows.map(Driver.fromMap).toList();
  }

  // MARK: - Trips

  Future<void> insertTrip(Trip trip) async {
    final d = await db;
    await d.insert('trips', trip.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateTrip(Trip trip) async {
    final d = await db;
    await d.update('trips', trip.toMap(),
        where: 'id = ?', whereArgs: [trip.id]);
  }

  Future<void> deleteTrip(String id) async {
    final d = await db;
    await d.delete('trips', where: 'id = ?', whereArgs: [id]);
  }

  Future<Trip?> getActiveTrip() async {
    final d = await db;
    final rows = await d.rawQuery('''
      SELECT trips.*, drivers.name AS driver_name
      FROM trips
      LEFT JOIN drivers ON drivers.id = trips.driver_id
      WHERE trips.is_active = 1
      LIMIT 1
    ''');
    if (rows.isEmpty) return null;
    return Trip.fromMap(rows.first);
  }

  Future<List<Trip>> getAllTrips() async {
    final d = await db;
    final rows = await d.rawQuery('''
      SELECT trips.*, drivers.name AS driver_name
      FROM trips
      LEFT JOIN drivers ON drivers.id = trips.driver_id
      ORDER BY trips.start_date DESC
    ''');
    return rows.map(Trip.fromMap).toList();
  }

  Future<List<Trip>> getTripsByDriver(String driverId) async {
    final d = await db;
    final rows = await d.rawQuery('''
      SELECT trips.*, drivers.name AS driver_name
      FROM trips
      LEFT JOIN drivers ON drivers.id = trips.driver_id
      WHERE trips.driver_id = ?
      ORDER BY trips.start_date DESC
    ''', [driverId]);
    return rows.map(Trip.fromMap).toList();
  }

  // MARK: - Route Points

  Future<void> insertRoutePoint(RoutePoint point) async {
    final d = await db;
    await d.insert('route_points', point.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<RoutePoint>> getRoutePoints(String tripId) async {
    final d = await db;
    final rows = await d.query(
      'route_points',
      where: 'trip_id = ?',
      whereArgs: [tripId],
      orderBy: 'timestamp ASC',
    );
    return rows.map(RoutePoint.fromMap).toList();
  }
}
