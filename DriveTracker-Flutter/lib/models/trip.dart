class Trip {
  final String id;
  final String driverId;
  final String? driverName;
  final DateTime startDate;
  final DateTime? endDate;
  final double totalKm;
  final double maxSpeed;
  final double minSpeed;
  final double maxSpeedLat;
  final double maxSpeedLon;
  final double minSpeedLat;
  final double minSpeedLon;
  final bool isActive;

  const Trip({
    required this.id,
    required this.driverId,
    this.driverName,
    required this.startDate,
    this.endDate,
    this.totalKm = 0,
    this.maxSpeed = 0,
    this.minSpeed = double.maxFinite,
    this.maxSpeedLat = 0,
    this.maxSpeedLon = 0,
    this.minSpeedLat = 0,
    this.minSpeedLon = 0,
    this.isActive = true,
  });

  Duration get duration {
    final end = endDate ?? DateTime.now();
    return end.difference(startDate);
  }

  String get formattedDuration {
    final d = duration;
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  double get safeMinSpeed =>
      minSpeed >= double.maxFinite ? 0 : minSpeed;

  Trip copyWith({
    double? totalKm,
    double? maxSpeed,
    double? minSpeed,
    double? maxSpeedLat,
    double? maxSpeedLon,
    double? minSpeedLat,
    double? minSpeedLon,
    bool? isActive,
    DateTime? endDate,
  }) {
    return Trip(
      id: id,
      driverId: driverId,
      driverName: driverName,
      startDate: startDate,
      endDate: endDate ?? this.endDate,
      totalKm: totalKm ?? this.totalKm,
      maxSpeed: maxSpeed ?? this.maxSpeed,
      minSpeed: minSpeed ?? this.minSpeed,
      maxSpeedLat: maxSpeedLat ?? this.maxSpeedLat,
      maxSpeedLon: maxSpeedLon ?? this.maxSpeedLon,
      minSpeedLat: minSpeedLat ?? this.minSpeedLat,
      minSpeedLon: minSpeedLon ?? this.minSpeedLon,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'driver_id': driverId,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate?.toIso8601String(),
        'total_km': totalKm,
        'max_speed': maxSpeed,
        'min_speed': minSpeed,
        'max_speed_lat': maxSpeedLat,
        'max_speed_lon': maxSpeedLon,
        'min_speed_lat': minSpeedLat,
        'min_speed_lon': minSpeedLon,
        'is_active': isActive ? 1 : 0,
      };

  factory Trip.fromMap(Map<String, dynamic> map) => Trip(
        id: map['id'] as String,
        driverId: map['driver_id'] as String,
        driverName: map['driver_name'] as String?,
        startDate: DateTime.parse(map['start_date'] as String),
        endDate: map['end_date'] != null
            ? DateTime.parse(map['end_date'] as String)
            : null,
        totalKm: (map['total_km'] as num?)?.toDouble() ?? 0,
        maxSpeed: (map['max_speed'] as num?)?.toDouble() ?? 0,
        minSpeed: (map['min_speed'] as num?)?.toDouble() ?? double.maxFinite,
        maxSpeedLat: (map['max_speed_lat'] as num?)?.toDouble() ?? 0,
        maxSpeedLon: (map['max_speed_lon'] as num?)?.toDouble() ?? 0,
        minSpeedLat: (map['min_speed_lat'] as num?)?.toDouble() ?? 0,
        minSpeedLon: (map['min_speed_lon'] as num?)?.toDouble() ?? 0,
        isActive: (map['is_active'] as int? ?? 1) == 1,
      );
}
