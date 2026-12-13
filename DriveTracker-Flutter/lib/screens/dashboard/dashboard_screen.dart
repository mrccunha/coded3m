import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/drivers_provider.dart';
import '../../providers/trips_provider.dart';
import '../../services/location_service.dart';
import '../../services/trip_manager.dart';
import '../../models/driver.dart';
import '../../widgets/speed_gauge.dart';
import '../../widgets/stat_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Tick every second to refresh duration display
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tripMgr = context.watch<TripManager>();
    final location = LocationService();

    if (tripMgr.activeTrip != null) {
      return _ActiveTripView(
          tripMgr: tripMgr, speed: location.currentSpeedKmh);
    }
    return _IdleView();
  }
}

// MARK: - Idle

class _IdleView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final drivers = context.watch<DriversProvider>().drivers;
    final tripMgr = context.read<TripManager>();

    return Scaffold(
      appBar: AppBar(title: const Text('DriveTracker')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.directions_car,
                  size: 72, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              const Text('Nenhuma viagem em andamento',
                  style: TextStyle(fontSize: 18)),
              const SizedBox(height: 24),
              if (drivers.isEmpty) ...[
                const Text('Cadastre um motorista para começar',
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  icon: const Icon(Icons.person_add),
                  label: const Text('Cadastrar Motorista'),
                  onPressed: () =>
                      DefaultTabController.of(context).animateTo(1),
                ),
              ] else
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                  ),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Iniciar Viagem',
                      style: TextStyle(fontSize: 16)),
                  onPressed: () => _pickDriver(context, drivers, tripMgr),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _pickDriver(
      BuildContext ctx, List<Driver> drivers, TripManager tripMgr) {
    showModalBottomSheet(
      context: ctx,
      builder: (_) => _DriverPicker(
        drivers: drivers,
        onSelect: (d) {
          Navigator.pop(ctx);
          tripMgr.startTrip(d);
        },
      ),
    );
  }
}

// MARK: - Active trip

class _ActiveTripView extends StatelessWidget {
  final TripManager tripMgr;
  final double speed;

  const _ActiveTripView({required this.tripMgr, required this.speed});

  String _km(double km) =>
      km < 1 ? '${(km * 1000).toStringAsFixed(0)} m' : '${km.toStringAsFixed(2)} km';

  @override
  Widget build(BuildContext context) {
    final trip = tripMgr.activeTrip!;

    return Scaffold(
      appBar: AppBar(
        title: Text(trip.driverName ?? 'Viagem'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('AO VIVO',
                  style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 12)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Speed gauge
            SizedBox(
              height: 200,
              child: SpeedGauge(speed: speed),
            ),
            const SizedBox(height: 16),
            // Stats grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.6,
              children: [
                StatCard(
                    title: 'Vel. Máxima',
                    value: '${trip.maxSpeed.toStringAsFixed(0)} km/h',
                    icon: Icons.arrow_upward,
                    color: Colors.red),
                StatCard(
                    title: 'Vel. Mínima',
                    value: '${trip.safeMinSpeed.toStringAsFixed(0)} km/h',
                    icon: Icons.arrow_downward,
                    color: Colors.blue),
                StatCard(
                    title: 'Distância',
                    value: _km(trip.totalKm),
                    icon: Icons.route,
                    color: Colors.orange),
                StatCard(
                    title: 'Duração',
                    value: trip.formattedDuration,
                    icon: Icons.timer,
                    color: Colors.purple),
              ],
            ),
            const SizedBox(height: 20),
            // Stop button
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
              ),
              icon: const Icon(Icons.stop),
              label: const Text('Encerrar Viagem',
                  style: TextStyle(fontSize: 16)),
              onPressed: () async {
                await tripMgr.stopTrip();
                if (context.mounted) {
                  context.read<TripsProvider>().load();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// MARK: - Driver picker bottom sheet

class _DriverPicker extends StatelessWidget {
  final List<Driver> drivers;
  final ValueChanged<Driver> onSelect;

  const _DriverPicker({required this.drivers, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Selecione o Motorista',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        ...drivers.map((d) => ListTile(
              leading: const Icon(Icons.person),
              title: Text(d.name),
              subtitle: Text('CNH ${d.licenseCategory} · ${d.licenseNumber}'),
              onTap: () => onSelect(d),
            )),
        const SizedBox(height: 16),
      ],
    );
  }
}
