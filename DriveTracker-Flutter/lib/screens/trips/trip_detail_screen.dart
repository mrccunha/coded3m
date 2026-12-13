import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../../models/route_point.dart';
import '../../models/trip.dart';
import '../../services/database_service.dart';
import '../../widgets/stat_card.dart';
import 'trip_map_view.dart';

class TripDetailScreen extends StatefulWidget {
  final Trip trip;
  const TripDetailScreen({super.key, required this.trip});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  List<RoutePoint> _points = [];
  bool _loadingPoints = true;
  bool _showAllPoints = false;

  @override
  void initState() {
    super.initState();
    _loadPoints();
  }

  Future<void> _loadPoints() async {
    final pts =
        await DatabaseService().getRoutePoints(widget.trip.id);
    if (mounted) setState(() {
      _points = pts;
      _loadingPoints = false;
    });
  }

  String _km(double km) =>
      km < 1 ? '${(km * 1000).toStringAsFixed(0)} m' : '${km.toStringAsFixed(2)} km';

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;

    return Scaffold(
      appBar: AppBar(title: Text(trip.driverName ?? 'Viagem')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Map
            SizedBox(
              height: 240,
              child: _loadingPoints
                  ? const Center(child: CircularProgressIndicator())
                  : TripMapView(trip: trip, points: _points),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.6,
                    children: [
                      StatCard(title: 'Distância', value: _km(trip.totalKm), icon: Icons.route, color: Colors.blue),
                      StatCard(title: 'Duração', value: trip.formattedDuration, icon: Icons.timer, color: Colors.purple),
                      StatCard(title: 'Vel. Máxima', value: '${trip.maxSpeed.toStringAsFixed(0)} km/h', icon: Icons.arrow_upward, color: Colors.red),
                      StatCard(title: 'Vel. Mínima', value: '${trip.safeMinSpeed.toStringAsFixed(0)} km/h', icon: Icons.arrow_downward, color: Colors.green),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Timestamps
                  _sectionTitle('Horários'),
                  Card(
                    child: Column(children: [
                      _infoTile('Início',
                          DateFormat('dd/MM/yyyy HH:mm:ss').format(trip.startDate)),
                      if (trip.endDate != null)
                        _infoTile('Fim',
                            DateFormat('dd/MM/yyyy HH:mm:ss').format(trip.endDate!))
                      else
                        _infoTile('Fim', 'Em andamento'),
                    ]),
                  ),
                  const SizedBox(height: 20),

                  // Speed events
                  _sectionTitle('Pontos de Velocidade'),
                  Card(
                    child: Column(children: [
                      _SpeedEventTile(
                        title: 'Velocidade Máxima',
                        speed: trip.maxSpeed,
                        lat: trip.maxSpeedLat,
                        lon: trip.maxSpeedLon,
                        icon: Icons.arrow_upward,
                        color: Colors.red,
                      ),
                      const Divider(height: 1),
                      _SpeedEventTile(
                        title: 'Velocidade Mínima',
                        speed: trip.safeMinSpeed,
                        lat: trip.minSpeedLat,
                        lon: trip.minSpeedLon,
                        icon: Icons.arrow_downward,
                        color: Colors.green,
                      ),
                    ]),
                  ),
                  const SizedBox(height: 20),

                  // Route points table
                  if (_points.isNotEmpty) ...[
                    _sectionTitle('Pontos GPS (${_points.length})'),
                    Card(
                      child: Column(
                        children: [
                          _PointsTableHeader(),
                          ...(_showAllPoints
                                  ? _points
                                  : _points.take(20).toList())
                              .map((p) => _PointsTableRow(point: p)),
                          if (!_showAllPoints && _points.length > 20)
                            TextButton(
                              onPressed: () =>
                                  setState(() => _showAllPoints = true),
                              child:
                                  Text('Ver todos ${_points.length} pontos'),
                            ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text.toUpperCase(),
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
                letterSpacing: 0.8)),
      );

  Widget _infoTile(String label, String value) => ListTile(
        dense: true,
        title: Text(label,
            style: const TextStyle(color: Colors.grey, fontSize: 13)),
        trailing: Text(value,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
      );
}

class _SpeedEventTile extends StatelessWidget {
  final String title;
  final double speed;
  final double lat;
  final double lon;
  final IconData icon;
  final Color color;

  const _SpeedEventTile({
    required this.title,
    required this.speed,
    required this.lat,
    required this.lon,
    required this.icon,
    required this.color,
  });

  String get _coords => '${lat.toStringAsFixed(6)}, ${lon.toStringAsFixed(6)}';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(title,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const Spacer(),
            Text('${speed.toStringAsFixed(0)} km/h',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: color, fontSize: 16)),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.location_on, size: 14, color: Colors.grey),
            const SizedBox(width: 4),
            Expanded(
                child: SelectableText(_coords,
                    style: const TextStyle(
                        fontSize: 12, color: Colors.grey))),
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: _coords));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Coordenadas copiadas!'),
                      duration: Duration(seconds: 2)),
                );
              },
              child: const Icon(Icons.copy, size: 16, color: Colors.blue),
            ),
          ]),
        ],
      ),
    );
  }
}

class _PointsTableHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
        fontWeight: FontWeight.bold, fontSize: 11, color: Colors.grey);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(children: const [
        SizedBox(width: 60, child: Text('Hora', style: style)),
        SizedBox(width: 55, child: Text('Vel.', style: style, textAlign: TextAlign.right)),
        Expanded(child: Text('Latitude', style: style, textAlign: TextAlign.right)),
        Expanded(child: Text('Longitude', style: style, textAlign: TextAlign.right)),
      ]),
    );
  }
}

class _PointsTableRow extends StatelessWidget {
  final RoutePoint point;
  const _PointsTableRow({required this.point});

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 11);
    return Column(
      children: [
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: Row(children: [
            SizedBox(
                width: 60,
                child: Text(
                    DateFormat('HH:mm:ss').format(point.timestamp),
                    style: style)),
            SizedBox(
                width: 55,
                child: Text(
                    '${point.speed.toStringAsFixed(0)}',
                    style: style,
                    textAlign: TextAlign.right)),
            Expanded(
                child: Text(point.latitude.toStringAsFixed(5),
                    style: style, textAlign: TextAlign.right)),
            Expanded(
                child: Text(point.longitude.toStringAsFixed(5),
                    style: style, textAlign: TextAlign.right)),
          ]),
        ),
      ],
    );
  }
}
