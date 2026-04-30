import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/alarm_model.dart';

class StorageService {
  static const String _alarmsKey = 'alarms';

  Future<List<AlarmModel>> loadAlarms() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_alarmsKey);
    if (jsonString == null) return [];
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((e) => AlarmModel.fromJson(e)).toList();
  }

  Future<void> saveAlarms(List<AlarmModel> alarms) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = alarms.map((e) => e.toJson()).toList();
    await prefs.setString(_alarmsKey, jsonEncode(jsonList));
  }

  Future<void> addAlarm(AlarmModel alarm) async {
    final alarms = await loadAlarms();
    alarms.add(alarm);
    await saveAlarms(alarms);
  }

  Future<void> updateAlarm(AlarmModel updatedAlarm) async {
    final alarms = await loadAlarms();
    final index = alarms.indexWhere((a) => a.id == updatedAlarm.id);
    if (index != -1) alarms[index] = updatedAlarm;
    await saveAlarms(alarms);
  }

  Future<void> deleteAlarm(String id) async {
    final alarms = await loadAlarms();
    alarms.removeWhere((a) => a.id == id);
    await saveAlarms(alarms);
  }
}
