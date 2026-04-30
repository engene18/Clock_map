import 'dart:async';
import 'package:workmanager/workmanager.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../services/alarm_service.dart';
import '../models/alarm_model.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    final storage = StorageService();
    final Position? current = await LocationService.getCurrentPosition();
    if (current == null) return Future.value(false);

    List<AlarmModel> alarms = await storage.loadAlarms();
    List<AlarmModel> activeAlarms = alarms.where((a) => a.isActive).toList();

    for (var alarm in activeAlarms) {
      double distance = LocationService.distanceBetween(
        current.latitude,
        current.longitude,
        alarm.latitude,
        alarm.longitude,
      );
      if (distance <= alarm.radius) {
        await AlarmService.trigger(alarm.name);
        break;
      }
    }
    return Future.value(true);
  });
}

Future<void> initializeBackgroundService() async {
  await Workmanager().initialize(
    callbackDispatcher,
    isInDebugMode: true,
  );
  await Workmanager().registerPeriodicTask(
    "geofence_check",
    "geofence_check",
    frequency: Duration(minutes: 15),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
  );
}
