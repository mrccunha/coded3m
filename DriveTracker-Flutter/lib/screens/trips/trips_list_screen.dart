import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/drivers_provider.dart';
import '../../providers/trips_provider.dart';
import '../../widgets/trip_row.dart';
import 'trip_detail_screen.dart';

class TripsListScreen extends StatefulWidget {
  const TripsListScreen({super.key});

  @override
  State<TripsListScreen> createState() => _TripsListScreenState();
}

class _TripsListScreenState extends State<TripsListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TripsProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TripsProvider>();
    final driversVm = context.watch<DriversProvider>();
    final trips = vm.displayedTrips;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Viagens'),
        actions: [
          PopupMenuButton<String?>(
            icon: const Icon(Icons.filter_list),
            tooltip: 'Filtrar por motorista',
            onSelected: vm.setFilter,
            itemBuilder: (_) => [
              const PopupMenuItem<String?>(
                value: null,
                child: Text('Todos os motoristas'),
              ),
              ...driversVm.drivers.map((d) => PopupMenuItem<String?>(
                    value: d.id,
                    child: Text(d.name),
                  )),
            ],
          ),
        ],
      ),
      body: trips.isEmpty
          ? _emptyState()
          : ListView.builder(
              itemCount: trips.length + 1, // +1 for summary header
              itemBuilder: (ctx, i) {
                if (i == 0) return _SummaryCard(vm: vm);
                final trip = trips[i - 1];
                return Dismissible(
                  key: ValueKey(trip.id),
                  direction: trip.isActive
                      ? DismissDirection.none
                      : DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => vm.deleteTrip(trip),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    title: TripRow(trip: trip),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => TripDetailScreen(trip: trip)),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _emptyState() => const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map_outlined, size: 64, color: Colors.blue),
            SizedBox(height: 16),
            Text('Nenhuma viagem registrada', style: TextStyle(fontSize: 18)),
            SizedBox(height: 8),
            Text('Inicie uma viagem no painel principal',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
}

class _SummaryCard extends StatelessWidget {
  final TripsProvider vm;
  const _SummaryCard({required this.vm});

  @override
  Widget build(BuildContext context) {
    final finished = vm.displayedTrips.where((t) => !t.isActive).length;
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _Stat(
                label: 'Total percorrido',
                value:
                    '${vm.totalKmAll.toStringAsFixed(2)} km'),
            const VerticalDivider(),
            _Stat(
                label: 'Viagens',
                value: '$finished finalizadas'),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label,
            style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}
