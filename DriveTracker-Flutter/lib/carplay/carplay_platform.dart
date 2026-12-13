import 'dart:async';
import 'package:flutter_carplay/flutter_carplay.dart';
import '../models/driver.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';
import '../services/trip_manager.dart';

Future<void> initCarPlayPlatform(
  DatabaseService db,
  LocationService location,
  TripManager tripMgr,
) async {
  FlutterCarplay.setRootTemplate(
    rootTemplate: await _buildRoot(db, location, tripMgr),
    animated: false,
  );
  _listenToTripChanges(db, location, tripMgr);
}

// MARK: - Root template selection

Future<CPTemplate> _buildRoot(
  DatabaseService db,
  LocationService location,
  TripManager tripMgr,
) async {
  if (tripMgr.activeTrip != null) {
    return _buildDashboard(location, tripMgr);
  }
  return _buildDriverList(db, location, tripMgr);
}

// MARK: - Driver list

Future<CPListTemplate> _buildDriverList(
  DatabaseService db,
  LocationService location,
  TripManager tripMgr,
) async {
  final drivers = await db.getAllDrivers();
  final items = drivers.map((d) => _driverItem(d, db, location, tripMgr)).toList();

  return CPListTemplate(
    title: 'Selecione o Motorista',
    sections: [
      CPListSection(items: items, header: 'Motoristas'),
    ],
    backButtonTitle: 'Voltar',
  );
}

CPListItem _driverItem(
  Driver driver,
  DatabaseService db,
  LocationService location,
  TripManager tripMgr,
) {
  return CPListItem(
    text: driver.name,
    detailText: 'CNH ${driver.licenseCategory} · ${driver.licenseNumber}',
    onPress: (complete, item) async {
      await tripMgr.startTrip(driver);
      FlutterCarplay.setRootTemplate(
        rootTemplate: _buildDashboard(location, tripMgr),
        animated: true,
      );
      _startDashTimer(location, tripMgr);
      complete();
    },
  );
}

// MARK: - Live dashboard

CPInformationTemplate _buildDashboard(
  LocationService location,
  TripManager tripMgr,
) {
  final trip = tripMgr.activeTrip;
  final speed = location.currentSpeedKmh;

  return CPInformationTemplate(
    title: 'Viagem em Andamento',
    layout: CPInformationTemplateLayout.leading,
    informationItems: [
      CPInformationItem(title: 'Motorista', detail: trip?.driverName ?? '—'),
      CPInformationItem(title: 'Velocidade', detail: _fmtSpeed(speed)),
      CPInformationItem(title: 'Vel. Máxima', detail: _fmtSpeed(trip?.maxSpeed ?? 0)),
      CPInformationItem(
          title: 'Vel. Mínima', detail: _fmtSpeed(trip?.safeMinSpeed ?? 0)),
      CPInformationItem(title: 'Distância', detail: _fmtKm(trip?.totalKm ?? 0)),
      CPInformationItem(
          title: 'Duração', detail: trip?.formattedDuration ?? '00:00:00'),
    ],
    actions: [
      CPTextButton(
        title: 'Encerrar Viagem',
        onPress: () async {
          await tripMgr.stopTrip();
          FlutterCarplay.setRootTemplate(
            rootTemplate: await _buildDriverList(DatabaseService(), location, tripMgr),
            animated: true,
          );
        },
      ),
    ],
  );
}

Timer? _dashTimer;

void _startDashTimer(LocationService location, TripManager tripMgr) {
  _dashTimer?.cancel();
  _dashTimer = Timer.periodic(const Duration(seconds: 1), (_) {
    if (tripMgr.activeTrip == null) {
      _dashTimer?.cancel();
      return;
    }
    FlutterCarplay.setRootTemplate(
      rootTemplate: _buildDashboard(location, tripMgr),
      animated: false,
    );
  });
}

void _listenToTripChanges(
  DatabaseService db,
  LocationService location,
  TripManager tripMgr,
) {
  tripMgr.addListener(() async {
    if (tripMgr.activeTrip == null) {
      _dashTimer?.cancel();
      FlutterCarplay.setRootTemplate(
        rootTemplate: await _buildDriverList(db, location, tripMgr),
        animated: true,
      );
    }
  });
}

// MARK: - Helpers

String _fmtSpeed(double kmh) =>
    kmh <= 0 ? '0 km/h' : '${kmh.toStringAsFixed(0)} km/h';

String _fmtKm(double km) =>
    km < 1 ? '${(km * 1000).toStringAsFixed(0)} m' : '${km.toStringAsFixed(2)} km';
