import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/drivers_provider.dart';
import 'providers/trips_provider.dart';
import 'services/trip_manager.dart';
import 'screens/home_screen.dart';

class DriveTrackerApp extends StatelessWidget {
  const DriveTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TripManager()),
        ChangeNotifierProvider(create: (_) => DriversProvider()..load()),
        ChangeNotifierProvider(create: (_) => TripsProvider()..load()),
      ],
      child: MaterialApp(
        title: 'DriveTracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.blue,
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorSchemeSeed: Colors.blue,
          brightness: Brightness.dark,
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
