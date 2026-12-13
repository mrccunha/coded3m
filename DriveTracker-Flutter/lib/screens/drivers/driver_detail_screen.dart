import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/driver.dart';
import '../../providers/trips_provider.dart';
import '../../widgets/trip_row.dart';
import '../trips/trip_detail_screen.dart';

class DriverDetailScreen extends StatelessWidget {
  final Driver driver;
  const DriverDetailScreen({super.key, required this.driver});

  @override
  Widget build(BuildContext context) {
    final tripsVm = context.watch<TripsProvider>();
    final trips = tripsVm.allTrips
        .where((t) => t.driverId == driver.id)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(driver.name)),
      body: ListView(
        children: [
          // Info section
          _Section(title: 'Informações', children: [
            _InfoRow(label: 'Nome', value: driver.name),
            _InfoRow(label: 'CNH', value: driver.licenseNumber),
            _InfoRow(label: 'Categoria', value: driver.licenseCategory),
            _InfoRow(
                label: 'Cadastrado em',
                value: DateFormat('dd/MM/yyyy').format(driver.createdAt)),
          ]),
          // Summary
          _Section(title: 'Resumo', children: [
            _InfoRow(
                label: 'Total de viagens',
                value: '${trips.where((t) => !t.isActive).length}'),
            _InfoRow(
                label: 'Total percorrido',
                value:
                    '${tripsVm.totalKmForDriver(driver.id).toStringAsFixed(2)} km'),
          ]),
          // Trips
          _Section(
            title: 'Viagens',
            children: trips.isEmpty
                ? [
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: Text('Nenhuma viagem registrada',
                          style: TextStyle(color: Colors.grey)),
                    )
                  ]
                : trips
                    .map((t) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: TripRow(trip: t),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => TripDetailScreen(trip: t)),
                          ),
                        ))
                    .toList(),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Text(title.toUpperCase(),
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                  letterSpacing: 0.8)),
        ),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      trailing: Text(value,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
    );
  }
}
