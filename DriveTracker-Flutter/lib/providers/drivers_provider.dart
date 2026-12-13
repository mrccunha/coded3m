import 'dart:io';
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
    String? photoPath,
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
      photoPath: photoPath,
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
    String? photoPath,
  }) async {
    final updated = driver.copyWith(
      name: name.trim(),
      licenseNumber: licenseNumber.trim(),
      licenseCategory: licenseCategory,
      photoPath: photoPath ?? driver.photoPath,
    );
    await _db.updateDriver(updated);
    await load();
  }

  Future<void> deleteDriver(Driver driver) async {
    // Remove photo file if exists
    if (driver.photoPath != null) {
      final f = File(driver.photoPath!);
      if (await f.exists()) await f.delete();
    }
    await _db.deleteDriver(driver.id);
    await load();
  }
}
