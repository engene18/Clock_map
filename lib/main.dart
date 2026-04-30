import 'package:flutter/material.dart';
import 'package:clockmap_fresh/screens/home_screen.dart';
import 'package:clockmap_fresh/services/location_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocationService.requestPermissions();
  runApp(const ClockMapApp());
}

class ClockMapApp extends StatelessWidget {
  const ClockMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClockMap',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
