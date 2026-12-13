import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_carplay/flutter_carplay.dart';
import '../models/driver.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';
import '../services/trip_manager.dart';

class CarPlayController {
  static final CarPlayController _instance = CarPlayController._();
  factory CarPlayController() => _instance;
  CarPlayController._();

  final _db = DatabaseService();
  final _location = LocationService();
  final _tripMgr = TripManager();

  Timer? _dashTimer;

  Future<void> init() async {
    if (!defaultTargetPlatform.name.contains('iOS') &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return; // CarPlay is iOS-only
    }
    FlutterCarplay.setRootTemplate(
        rootTemplate: await _buildRoot(), animated: false);
    _listenToTripChanges();
  }

  // MARK: - Root template selection

  Future<CPTemplate> _buildRoot() async {
    if (_tripMgr.activeTrip != null) {
      return _buildDashboard();
    }
    return _buildDriverList();
  }

  // MARK: - Driver list

  Future<CPListTemplate> _buildDriverList() async {
    final drivers = await _db.getAllDrivers();
    final items = drivers.map(_driverItem).toList();

    return CPListTemplate(
      title: 'Selecione o Motorista',
      sections: [
        CPListSection(items: items, header: 'Motoristas'),
      ],
      backButtonTitle: 'Voltar',
    );
  }

  CPListItem _driverItem(Driver driver) {
    return CPListItem(
      text: driver.name,
      detailText: 'CNH ${driver.licenseCategory} · ${driver.licenseNumber}',
      onPress: (complete, item) async {
        await _tripMgr.startTrip(driver);
        FlutterCarplay.setRootTemplate(
            rootTemplate: _buildDashboard(), animated: true);
        _startDashTimer();
        complete();
      },
    );
  }

  // MARK: - Live dashboard

  CPInformationTemplate _buildDashboard() {
    final trip = _tripMgr.activeTrip;
    final speed = _location.currentSpeedKmh;

    return CPInformationTemplate(
      title: 'Viagem em Andamento',
      layout: CPInformationTemplateLayout.leading,
      informationItems: [
        CPInformationItem(
            title: 'Motorista', detail: trip?.driverName ?? '—'),
        CPInformationItem(
            title: 'Velocidade', detail: _fmtSpeed(speed)),
        CPInformationItem(
            title: 'Vel. Máxima', detail: _fmtSpeed(trip?.maxSpeed ?? 0)),
        CPInformationItem(
            title: 'Vel. Mínima',
            detail: _fmtSpeed(trip?.safeMinSpeed ?? 0)),
        CPInformationItem(
            title: 'Distância', detail: _fmtKm(trip?.totalKm ?? 0)),
        CPInformationItem(
            title: 'Duração', detail: trip?.formattedDuration ?? '00:00:00'),
      ],
      actions: [
        CPTextButton(
          title: 'Encerrar Viagem',
          onPress: () async {
            _dashTimer?.cancel();
            await _tripMgr.stopTrip();
            FlutterCarplay.setRootTemplate(
                rootTemplate: await _buildDriverList(), animated: true);
          },
        ),
      ],
    );
  }

  void _startDashTimer() {
    _dashTimer?.cancel();
    _dashTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_tripMgr.activeTrip == null) {
        _dashTimer?.cancel();
        return;
      }
      FlutterCarplay.setRootTemplate(
          rootTemplate: _buildDashboard(), animated: false);
    });
  }

  void _listenToTripChanges() {
    _tripMgr.addListener(() async {
      if (_tripMgr.activeTrip == null) {
        _dashTimer?.cancel();
        FlutterCarplay.setRootTemplate(
            rootTemplate: await _buildDriverList(), animated: true);
      }
    });
  }

  // MARK: - Helpers

  String _fmtSpeed(double kmh) =>
      kmh <= 0 ? '0 km/h' : '${kmh.toStringAsFixed(0)} km/h';

  String _fmtKm(double km) => km < 1
      ? '${(km * 1000).toStringAsFixed(0)} m'
      : '${km.toStringAsFixed(2)} km';
}
