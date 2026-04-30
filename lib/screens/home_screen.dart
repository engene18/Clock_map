import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../services/alarm_service.dart';
import '../models/alarm_model.dart';
import 'map_picker_screen.dart';
import 'alarms_list_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService();
  List<AlarmModel> _activeAlarms = [];
  LatLng? _currentLocation;
  Timer? _geofenceTimer;
  bool _alarmDialogShown = false;
  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _loadData();
    await _getCurrentLocation();
    _startPeriodicCheck();
  }

  Future<void> _getCurrentLocation() async {
    final pos = await LocationService.getCurrentPosition();
    if (pos != null) {
      setState(() {
        _currentLocation = LatLng(pos.latitude, pos.longitude);
        _mapReady = true;
      });
    } else {
      setState(() => _mapReady = true);
    }
  }

  void _startPeriodicCheck() {
    _geofenceTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      await _checkGeofence();
    });
  }

  Future<void> _checkGeofence() async {
    final pos = await LocationService.getCurrentPosition();
    if (pos == null) return;
    setState(() {
      _currentLocation = LatLng(pos.latitude, pos.longitude);
    });

    final alarms = await _storage.loadAlarms();
    final activeAlarms = alarms.where((a) => a.isActive).toList();

    for (var a in activeAlarms) {
      double dist = LocationService.distanceBetween(
          pos.latitude, pos.longitude, a.latitude, a.longitude);
      if (dist <= a.radius) {
        await _triggerAlarm(a.name, dist);
        break; // сработает только первый попавшийся в радиусе
      }
    }
  }

  Future<void> _triggerAlarm(String alarmName, double distance) async {
    await AlarmService.trigger(alarmName);
    if (!_alarmDialogShown && mounted) {
      _alarmDialogShown = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text('🔔 You are near: $alarmName'),
          content: Text('Distance: ${distance.toStringAsFixed(0)} meters'),
          actions: [
            ElevatedButton(
              onPressed: () async {
                await AlarmService.stop();
                _alarmDialogShown = false;
                Navigator.of(ctx).pop();
              },
              child: const Text('Stop Alarm'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            ),
          ],
        ),
      ).then((_) => _alarmDialogShown = false);
    }
  }

  Future<void> _loadData() async {
    final alarms = await _storage.loadAlarms();
    setState(() {
      _activeAlarms = alarms.where((a) => a.isActive).toList();
    });
  }

  Future<void> _updateAlarm(AlarmModel alarm, bool newValue) async {
    final updated = alarm.copyWith(isActive: newValue);
    await _storage.updateAlarm(updated);
    await _loadData();
  }

  @override
  void dispose() {
    _geofenceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'ClockMap',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepPurple, // фиолетовый
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const AlarmsListScreen()));
              await _loadData();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Карта с закруглёнными углами
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 200,
                child: !_mapReady
                    ? const Center(child: CircularProgressIndicator())
                    : _currentLocation == null
                    ? const Center(child: Text('Location not available'))
                    : GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _currentLocation!,
                    zoom: 15,
                  ),
                  markers: {
                    Marker(
                      markerId: const MarkerId('current'),
                      position: _currentLocation!,
                      infoWindow: const InfoWindow(title: 'You are here'),
                    ),
                  },
                ),
              ),
            ),
          ),
          // Список активных будильников
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Active Alarms',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MapPickerScreen()),
                    );
                    if (result != null) await _loadData();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Alarm'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _activeAlarms.isEmpty
                ? const Center(
              child: Text(
                'No active alarms',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
                : ListView.builder(
              itemCount: _activeAlarms.length,
              itemBuilder: (ctx, i) {
                final alarm = _activeAlarms[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: const Icon(Icons.location_on, color: Colors.deepPurple),
                    title: Text(
                      alarm.name,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text('Radius: ${alarm.radius} m'),
                    trailing: Switch(
                      value: alarm.isActive,
                      activeColor: Colors.deepPurple,
                      onChanged: (newValue) async {
                        await _updateAlarm(alarm, newValue);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}