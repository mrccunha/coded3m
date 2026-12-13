import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/trip.dart';

class TripRow extends StatelessWidget {
  final Trip trip;
  const TripRow({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final dateStr =
        DateFormat('dd/MM/yyyy HH:mm').format(trip.startDate);

    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: trip.isActive ? Colors.green : Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    trip.driverName ?? '—',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  if (trip.isActive) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('AO VIVO',
                          style: TextStyle(
                              color: Colors.green,
                              fontSize: 10,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ],
              ),
              Text(dateStr,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              Row(
                children: [
                  const Icon(Icons.route, size: 12, color: Colors.grey),
                  const SizedBox(width: 3),
                  Text('${trip.totalKm.toStringAsFixed(1)} km',
                      style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(width: 10),
                  const Icon(Icons.arrow_upward, size: 12, color: Colors.grey),
                  Text('${trip.maxSpeed.toStringAsFixed(0)} km/h',
                      style: const TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
