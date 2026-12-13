import 'package:flutter/foundation.dart';
import '../models/trip.dart';
import '../services/database_service.dart';

class TripsProvider extends ChangeNotifier {
  final _db = DatabaseService();

  List<Trip> _trips = [];
  List<Trip> get allTrips => _trips;

  String? _filterDriverId;
  String? get filterDriverId => _filterDriverId;

  List<Trip> get displayedTrips {
    if (_filterDriverId == null) return _trips;
    return _trips.where((t) => t.driverId == _filterDriverId).toList();
  }

  double get totalKmAll =>
      _trips.where((t) => !t.isActive).fold(0, (s, t) => s + t.totalKm);

  double totalKmForDriver(String driverId) => _trips
      .where((t) => t.driverId == driverId && !t.isActive)
      .fold(0, (s, t) => s + t.totalKm);

  Future<void> load() async {
    _trips = await _db.getAllTrips();
    notifyListeners();
  }

  void setFilter(String? driverId) {
    _filterDriverId = driverId;
    notifyListeners();
  }

  Future<void> deleteTrip(Trip trip) async {
    await _db.deleteTrip(trip.id);
    await load();
  }
}
