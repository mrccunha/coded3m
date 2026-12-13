import 'package:flutter/material.dart';
import 'app.dart';
import 'carplay/carplay_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize CarPlay (iOS only – no-op on Android)
  await CarPlayController().init();

  runApp(const DriveTrackerApp());
}
