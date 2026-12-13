import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/driver.dart';
import '../services/database_service.dart';

class DriversProvider extends ChangeNotifier {
  final _db = DatabaseService();

  List<Driver> _drivers = [];
  List<Driver> get drivers => _drivers;

  String? errorMessage;

  Future<void> load() async {
    _drivers = await _db.getAllDrivers();
    notifyListeners();
  }

  Future<void> addDriver({
    required String name,
    required String licenseNumber,
    required String licenseCategory,
    Uint8List? photoData,
  }) async {
    if (name.trim().isEmpty) {
      errorMessage = 'O nome não pode ser vazio.';
      notifyListeners();
      return;
    }
    if (licenseNumber.trim().isEmpty) {
      errorMessage = 'Informe o número da CNH.';
      notifyListeners();
      return;
    }

    final driver = Driver(
      id: const Uuid().v4(),
      name: name.trim(),
      licenseNumber: licenseNumber.trim(),
      licenseCategory: licenseCategory,
      photoData: photoData,
      createdAt: DateTime.now(),
    );
    await _db.insertDriver(driver);
    errorMessage = null;
    await load();
  }

  Future<void> updateDriver(
    Driver driver, {
    required String name,
    required String licenseNumber,
    required String licenseCategory,
    Uint8List? photoData,
  }) async {
    final updated = driver.copyWith(
      name: name.trim(),
      licenseNumber: licenseNumber.trim(),
      licenseCategory: licenseCategory,
      photoData: photoData ?? driver.photoData,
    );
    await _db.updateDriver(updated);
    await load();
  }

  Future<void> deleteDriver(Driver driver) async {
    await _db.deleteDriver(driver.id);
    await load();
  }
}
