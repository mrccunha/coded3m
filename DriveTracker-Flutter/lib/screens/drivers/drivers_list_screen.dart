import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/drivers_provider.dart';
import '../../providers/trips_provider.dart';
import '../../models/driver.dart';
import '../../widgets/driver_row.dart';
import 'add_edit_driver_screen.dart';
import 'driver_detail_screen.dart';

class DriversListScreen extends StatefulWidget {
  const DriversListScreen({super.key});

  @override
  State<DriversListScreen> createState() => _DriversListScreenState();
}

class _DriversListScreenState extends State<DriversListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DriversProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DriversProvider>();
    final tripsVm = context.watch<TripsProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Motoristas')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openAddEdit(context, null),
        child: const Icon(Icons.add),
      ),
      body: vm.drivers.isEmpty
          ? _emptyState(context)
          : ListView.separated(
              itemCount: vm.drivers.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (ctx, i) {
                final driver = vm.drivers[i];
                return Dismissible(
                  key: ValueKey(driver.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (_) => _confirmDelete(context),
                  onDismissed: (_) => vm.deleteDriver(driver),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    title: DriverRow(
                      driver: driver,
                      totalKm: tripsVm.totalKmForDriver(driver.id),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _openAddEdit(context, driver),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => DriverDetailScreen(driver: driver)),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _emptyState(BuildContext ctx) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_add, size: 64, color: Colors.blue),
            const SizedBox(height: 16),
            const Text('Nenhum motorista cadastrado',
                style: TextStyle(fontSize: 18)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _openAddEdit(ctx, null),
              child: const Text('Cadastrar Motorista'),
            ),
          ],
        ),
      );

  void _openAddEdit(BuildContext ctx, Driver? driver) {
    Navigator.push(
      ctx,
      MaterialPageRoute(
          builder: (_) => AddEditDriverScreen(driver: driver)),
    ).then((_) => ctx.read<DriversProvider>().load());
  }

  Future<bool?> _confirmDelete(BuildContext ctx) => showDialog<bool>(
        context: ctx,
        builder: (_) => AlertDialog(
          title: const Text('Excluir motorista?'),
          content: const Text(
              'Todas as viagens deste motorista também serão excluídas.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Excluir',
                    style: TextStyle(color: Colors.red))),
          ],
        ),
      );
}
