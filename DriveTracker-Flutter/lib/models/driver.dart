import 'dart:typed_data';

class Driver {
  final String id;
  final String name;
  final String licenseNumber;
  final String licenseCategory;
  final Uint8List? photoData;
  final DateTime createdAt;

  // Computed — populated by queries
  final double totalKm;
  final int tripsCount;

  const Driver({
    required this.id,
    required this.name,
    required this.licenseNumber,
    required this.licenseCategory,
    this.photoData,
    required this.createdAt,
    this.totalKm = 0,
    this.tripsCount = 0,
  });

  Driver copyWith({
    String? name,
    String? licenseNumber,
    String? licenseCategory,
    Uint8List? photoData,
    double? totalKm,
    int? tripsCount,
  }) {
    return Driver(
      id: id,
      name: name ?? this.name,
      licenseNumber: licenseNumber ?? this.licenseNumber,
      licenseCategory: licenseCategory ?? this.licenseCategory,
      photoData: photoData ?? this.photoData,
      createdAt: createdAt,
      totalKm: totalKm ?? this.totalKm,
      tripsCount: tripsCount ?? this.tripsCount,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'license_number': licenseNumber,
        'license_category': licenseCategory,
        'photo_data': photoData,
        'created_at': createdAt.toIso8601String(),
      };

  factory Driver.fromMap(Map<String, dynamic> map) => Driver(
        id: map['id'] as String,
        name: map['name'] as String,
        licenseNumber: map['license_number'] as String,
        licenseCategory: map['license_category'] as String,
        photoData: map['photo_data'] as Uint8List?,
        createdAt: DateTime.parse(map['created_at'] as String),
        totalKm: (map['total_km'] as num?)?.toDouble() ?? 0,
        tripsCount: (map['trips_count'] as num?)?.toInt() ?? 0,
      );
}
