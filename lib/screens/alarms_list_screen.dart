import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/alarm_model.dart';
import 'map_picker_screen.dart';

class AlarmsListScreen extends StatefulWidget {
  const AlarmsListScreen({super.key});

  @override
  State<AlarmsListScreen> createState() => _AlarmsListScreenState();
}

class _AlarmsListScreenState extends State<AlarmsListScreen> {
  final StorageService _storage = StorageService();
  List<AlarmModel> _alarms = [];

  @override
  void initState() {
    super.initState();
    _loadAlarms();
  }

  Future<void> _loadAlarms() async {
    final alarms = await _storage.loadAlarms();
    setState(() => _alarms = alarms);
  }

  Future<void> _toggleActive(AlarmModel alarm) async {
    final updated = alarm.copyWith(isActive: !alarm.isActive);
    await _storage.updateAlarm(updated);
    await _loadAlarms();
  }

  Future<void> _deleteAlarm(String id) async {
    await _storage.deleteAlarm(id);
    await _loadAlarms();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Alarms')),
      body: ListView.builder(
        itemCount: _alarms.length,
        itemBuilder: (ctx, i) {
          final alarm = _alarms[i];
          return Dismissible(
            key: Key(alarm.id),
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (_) => _deleteAlarm(alarm.id),
            child: ListTile(
              title: Text(alarm.name),
              subtitle: Text('Radius: ${alarm.radius}m  |  Lat: ${alarm.latitude.toStringAsFixed(4)}'),
              trailing: Switch(
                value: alarm.isActive,
                onChanged: (_) => _toggleActive(alarm),
              ),
            ),
          );
        },
      ),
      // Плавающая кнопка удалена – добавление доступно только на главном экране
    );
  }
}