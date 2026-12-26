import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/sync_service.dart';
import '../models/schedule_data.dart';

class ScheduleStorage {
  static const String _storageKey = 'schedules';

  Future<List<ScheduleData>> load() async {
    final prefs =
        await SharedPreferences.getInstance();

    final savedSchedules =
        prefs.getStringList(_storageKey);

    if (savedSchedules == null) {
      return [];
    }

    final result = <ScheduleData>[];
    for (final item in savedSchedules) {
      try {
        result.add(ScheduleData.fromJson(jsonDecode(item)));
      } catch (_) {}
    }
    return result;
  }

  Future<void> save(
    List<ScheduleData> schedules,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    final data = schedules
        .map(
          (schedule) =>
              jsonEncode(schedule.toJson()),
        )
        .toList();

    await prefs.setStringList(
      _storageKey,
      data,
    );

    SyncService.instance.pushSoon();
  }

  List<ScheduleData> get _defaultSchedules {
    return [
      const ScheduleData(
        startHour: 9,
        startMinute: 0,
        endHour: 12,
        endMinute: 0,
        title: '予定のサンプル',
        type: ScheduleType.normal,
        travelTimeMinutes: 0,
      ),
      const ScheduleData(
        startHour: 18,
        startMinute: 0,
        endHour: 22,
        endMinute: 0,
        title: 'もうひとつの予定',
        type: ScheduleType.partTime,
        travelTimeMinutes: 30,
      ),
    ];
  }
}
