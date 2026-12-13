import 'dart:io';
import 'package:flutter/material.dart';
import '../models/driver.dart';

class DriverRow extends StatelessWidget {
  final Driver driver;
  final double? totalKm;

  const DriverRow({super.key, required this.driver, this.totalKm});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _avatar(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(driver.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              Text(
                'CNH ${driver.licenseCategory} · ${driver.licenseNumber}',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
              if (totalKm != null)
                Text(
                  '${totalKm!.toStringAsFixed(1)} km · ${driver.tripsCount} viagem(ns)',
                  style: TextStyle(color: Colors.grey[400], fontSize: 11),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _avatar() {
    if (driver.photoPath != null) {
      return CircleAvatar(
        radius: 26,
        backgroundImage: FileImage(File(driver.photoPath!)),
      );
    }
    return CircleAvatar(
      radius: 26,
      backgroundColor: Colors.blue.withOpacity(0.15),
      child: const Icon(Icons.person, color: Colors.blue, size: 28),
    );
  }
}
