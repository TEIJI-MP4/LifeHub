import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../weather/models/weather_data.dart';
import '../weather/services/weather_service.dart';

import 'widgets/date_card.dart';
import 'widgets/todo_card.dart';
import 'widgets/weather_card.dart';
import 'widgets/quote_card.dart';
import 'widgets/schedule_card.dart';
import 'widgets/progress_card.dart';
import '../todo/services/todo_storage.dart';

class HomePage extends StatefulWidget {
  final VoidCallback onWeatherTap;
  final VoidCallback onDateTap;
  final VoidCallback onScheduleTap;

  const HomePage({
    super.key,
    required this.onWeatherTap,
    required this.onDateTap,
    required this.onScheduleTap,
  });

  @override
  State<HomePage> createState() =>
      _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  final WeatherService _weatherService =
      WeatherService();

  WeatherData? _weather;
  late final AnimationController _wiggle = AnimationController(vsync: this, duration: const Duration(milliseconds: 140))..repeat(reverse: true);
  bool _editing = false;
  Set<String> _hidden = {'progress'};
  int _completed = 0;
  int _total = 0;
  static const _labels = {
    'date': '日付',
    'weather': '天気',
    'quote': '今日のひとこと',
    'schedule': '予定',
    'todo': 'ToDo',
    'progress': '今日の目標',
  };

  @override
  void initState() {
    super.initState();

    _loadWeather();
    _loadLayout();
  }

  static const String _weatherCacheKey =
      'weather_cache';

  Future<void> _loadWeather() async {
    // 前回の天気を先に表示して、体感の待ち時間をなくす
    try {
      final prefs =
          await SharedPreferences.getInstance();
      final cached =
          prefs.getString(_weatherCacheKey);
      if (cached != null && mounted) {
        final map = jsonDecode(cached)
            as Map<String, dynamic>;
        setState(() {
          _weather = WeatherData(
            locationName:
                map['locationName'] as String? ??
                    '現在地',
            weatherDescription:
                map['weatherDescription']
                        as String? ??
                    '',
            weatherIcon:
                map['weatherIcon'] as String? ??
                    '',
            currentTemperature:
                map['currentTemperature']
                        as int? ??
                    0,
            highTemperature:
                map['highTemperature'] as int? ??
                    0,
            lowTemperature:
                map['lowTemperature'] as int? ??
                    0,
            hourlyForecast: const [],
          );
        });
      }
    } catch (_) {
      // キャッシュが壊れていても通常取得を続ける
    }

    try {
      final weather =
          await _weatherService.fetchWeather(
        '現在地',
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _weather = weather;
      });

      final prefs =
          await SharedPreferences.getInstance();
      await prefs.setString(
        _weatherCacheKey,
        jsonEncode({
          'locationName': weather.locationName,
          'weatherDescription':
              weather.weatherDescription,
          'weatherIcon': weather.weatherIcon,
          'currentTemperature':
              weather.currentTemperature,
          'highTemperature':
              weather.highTemperature,
          'lowTemperature':
              weather.lowTemperature,
        }),
      );
    } catch (e) {
      debugPrint(
        'ホーム画面の天気取得エラー: $e',
      );
    }
  }


  Future<void> _loadLayout() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('home_hidden_widgets');
    final todos = await TodoStorage().load();
    if (!mounted) return;
    setState(() {
      if (saved != null) _hidden = saved.toSet();
      _total = todos.length;
      _completed = todos.where((t) => t.isCompleted).length;
    });
  }

  Future<void> _saveLayout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('home_hidden_widgets', _hidden.toList());
  }

  @override
  void dispose() {
    _wiggle.dispose();
    super.dispose();
  }

  Widget _editable(String id, Widget child) {
    final content = GestureDetector(
      onLongPress: () => setState(() => _editing = true),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          if (_editing)
            Positioned(
              top: -8,
              left: -8,
              child: Material(
                color: Colors.grey.shade700,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    setState(() => _hidden.add(id));
                    _saveLayout();
                  },
                  child: const Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(Icons.remove, size: 18, color: Colors.white),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    if (!_editing) return content;
    return AnimatedBuilder(
      animation: _wiggle,
      builder: (context, child) => Transform.rotate(
        angle: math.sin(_wiggle.value * math.pi * 2) * 0.012,
        child: child,
      ),
      child: content,
    );
  }

  Future<void> _showAddSheet() async {
    final hidden = _labels.keys.where(_hidden.contains).toList();
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('ウィジェットを追加', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (hidden.isEmpty)
                const Text('追加できるウィジェットはありません')
              else
                for (final id in hidden)
                  ListTile(
                    leading: const Icon(Icons.add_circle_outline),
                    title: Text(_labels[id]!),
                    onTap: () {
                      setState(() => _hidden.remove(id));
                      _saveLayout();
                      Navigator.pop(sheetContext);
                    },
                  ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showDate = !_hidden.contains('date');
    final showWeather = !_hidden.contains('weather');
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text('LifeHub'),
        actions: _editing
            ? [
                IconButton(onPressed: _showAddSheet, icon: const Icon(Icons.add)),
                TextButton(
                  onPressed: () => setState(() => _editing = false),
                  child: const Text('完了'),
                ),
              ]
            : [
                TextButton(
                  onPressed: () => setState(() => _editing = true),
                  child: const Text('編集'),
                ),
              ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showDate || showWeather) ...[
                IntrinsicHeight(
                  child: Row(
                    children: [
                      if (showDate)
                        Expanded(child: _editable('date', DateCard(onTap: _editing ? () {} : widget.onDateTap))),
                      if (showDate && showWeather) const SizedBox(width: 12),
                      if (showWeather)
                        Expanded(child: _editable('weather', WeatherCard(onTap: _editing ? () {} : widget.onWeatherTap, weather: _weather))),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (!_hidden.contains('quote')) ...[
                _editable('quote', const QuoteCard()),
                const SizedBox(height: 16),
              ],
              if (!_hidden.contains('schedule')) ...[
                _editable('schedule', ScheduleCard(onScheduleTap: _editing ? () {} : widget.onScheduleTap)),
                const SizedBox(height: 16),
              ],
              if (!_hidden.contains('todo')) ...[
                _editable('todo', const TodoCard()),
                const SizedBox(height: 16),
              ],
              if (!_hidden.contains('progress')) ...[
                _editable('progress', ProgressCard(completedCount: _completed, totalCount: _total)),
                const SizedBox(height: 16),
              ],
              if (_editing)
                OutlinedButton.icon(
                  onPressed: _showAddSheet,
                  icon: const Icon(Icons.add),
                  label: const Text('ウィジェットを追加'),
                ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
