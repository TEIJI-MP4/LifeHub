import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/sync_service.dart';
import '../models/event_data.dart';

class EventStorage {
  static const String _storageKey =
      'calendar_events';

  Future<List<EventData>> load() async {
    final prefs =
        await SharedPreferences.getInstance();

    final savedEvents =
        prefs.getStringList(
      _storageKey,
    );

    if (savedEvents == null) {
      return [];
    }

    final result = <EventData>[];
    for (final item in savedEvents) {
      try {
        result.add(EventData.fromJson(jsonDecode(item)));
      } catch (_) {}
    }
    return result;
  }

  Future<void> save(
    List<EventData> events,
  ) async {
    final prefs =
        await SharedPreferences.getInstance();

    final data = events.map((event) {
      return jsonEncode(
        event.toJson(),
      );
    }).toList();

    await prefs.setStringList(
      _storageKey,
      data,
    );

    SyncService.instance.pushSoon();
  }
}
