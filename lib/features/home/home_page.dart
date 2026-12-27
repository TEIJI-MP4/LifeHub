import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../core/app_version.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../weather/models/weather_data.dart';
import '../weather/services/weather_service.dart';

import 'widgets/date_card.dart';
import 'widgets/todo_card.dart';
import 'widgets/weather_card.dart';
import 'widgets/quote_card.dart';
import 'widgets/schedule_card.dart';
import 'widgets/progress_card.dart';
import 'widgets/clock_card.dart';
import 'widgets/battery_card.dart';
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
  late final AnimationController _wiggle = AnimationController(vsync: this, duration: const Duration(milliseconds: 220))..repeat(reverse: true);
  bool _editing = false;
  Set<String> _hidden = {'progress', 'clock', 'battery'};
  List<String> _order = ['date', 'weather', 'clock', 'battery', 'quote', 'schedule', 'todo', 'progress'];
  Map<String, double> _heights = {};
  Set<String> _half = {'date', 'weather'};
  double _resizeStartHeight = 0;
  Offset _resizeStartPos = Offset.zero;
  bool _resizing = false;
  int _completed = 0;
  int _total = 0;
  static const _labels = {
    'date': '日付',
    'weather': '天気',
    'quote': '今日のひとこと',
    'schedule': '予定',
    'todo': 'ToDo',
    'progress': '今日の目標',
    'clock': '時計',
    'battery': 'バッテリー',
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
    final savedOrder = prefs.getStringList('home_widget_order');
    final savedSizes = prefs.getString('home_widget_sizes');
    final savedHalf = prefs.getStringList('home_widget_half');
    final todos = await TodoStorage().load();
    if (!mounted) return;
    setState(() {
      if (saved != null) _hidden = saved.toSet();
      if (savedSizes != null) { try { _heights = (jsonDecode(savedSizes) as Map).map((k, v) => MapEntry(k.toString(), (v as num).toDouble())); } catch (_) {} }
      if (savedHalf != null) _half = savedHalf.toSet();
      if (savedOrder != null && savedOrder.isNotEmpty) { _order = []; for (final id in savedOrder) { if (id == 'top') { _order.addAll(['date', 'weather']); } else { _order.add(id); } } for (final id in ['date','weather','clock','battery','quote','schedule','todo','progress']) { if (!_order.contains(id)) _order.add(id); } }
      _total = todos.length;
      _completed = todos.where((t) => t.isCompleted).length;
    });
  }

  Future<void> _saveLayout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('home_hidden_widgets', _hidden.toList());
    await prefs.setStringList('home_widget_order', _order);
    await prefs.setString('home_widget_sizes', jsonEncode(_heights));
    await prefs.setStringList('home_widget_half', _half.toList());
  }

  @override
  void dispose() {
    _wiggle.dispose();
    super.dispose();
  }

  Widget _editable(String id, Widget child) {
    final content = GestureDetector(
      onLongPress: _editing ? null : () => setState(() => _editing = true),
      child: Stack(
        fit: _heights.containsKey(id) ? StackFit.expand : StackFit.loose,
        clipBehavior: Clip.none,
        children: [
          if (_heights.containsKey(id)) Positioned.fill(child: child) else child,
          if (_editing)
            Positioned(
              bottom: -8,
              right: -8,
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (d) {
                  const defaults = {'top':148.0,'date':148.0,'weather':148.0,'clock':110.0,'battery':110.0,'quote':84.0,'schedule':180.0,'todo':140.0,'progress':120.0};
                  _resizeStartHeight = _heights[id] ?? defaults[id] ?? 120;
                  _resizeStartPos = d.position;
                  setState(() => _resizing = true);
                },
                onPointerMove: (d) {
                  final total = d.position - _resizeStartPos;
                  setState(() {
                    _heights[id] = (_resizeStartHeight + total.dy).clamp(84, 280);
                    if (total.dx < -48) _half.add(id);
                    if (total.dx > 48) _half.remove(id);
                  });
                },
                onPointerUp: (_) { setState(() => _resizing = false); _saveLayout(); },
                onPointerCancel: (_) => setState(() => _resizing = false),
                child: const SizedBox(width: 56, height: 56, child: Center(child: Text('🍌', style: TextStyle(fontSize: 34)))),
              ),
            ),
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
    Widget sized = content;
    if (_heights.containsKey(id)) sized = SizedBox(height: _heights[id], child: content);
    if (_half.contains(id)) sized = Align(alignment: Alignment.centerLeft, child: FractionallySizedBox(widthFactor: 0.5, child: sized));
    if (!_editing || _resizing) return sized;
    return AnimatedBuilder(
      animation: _wiggle,
      builder: (context, child) => Transform.rotate(
        angle: math.sin(_wiggle.value * math.pi * 2) * 0.004,
        child: child,
      ),
      child: sized,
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


  Widget _block(String id, bool showDate, bool showWeather) {
    switch (id) {
      case 'date':
        return _hidden.contains('date') ? const SizedBox.shrink() : SizedBox(height: _heights['date'] ?? 148, child: _editable('date', DateCard(onTap: _editing ? () {} : widget.onDateTap)));
      case 'weather':
        return _hidden.contains('weather') ? const SizedBox.shrink() : SizedBox(height: _heights['weather'] ?? 148, child: _editable('weather', WeatherCard(onTap: _editing ? () {} : widget.onWeatherTap, weather: _weather)));
      case 'clock':
        return _hidden.contains('clock') ? const SizedBox.shrink() : _editable('clock', const ClockCard());
      case 'battery':
        return _hidden.contains('battery') ? const SizedBox.shrink() : _editable('battery', const BatteryCard());
      case 'quote':
        return _hidden.contains('quote') ? const SizedBox.shrink() : _editable('quote', const QuoteCard());
      case 'schedule':
        return _hidden.contains('schedule') ? const SizedBox.shrink() : _editable('schedule', ScheduleCard(onScheduleTap: _editing ? () {} : widget.onScheduleTap));
      case 'todo':
        return _hidden.contains('todo') ? const SizedBox.shrink() : _editable('todo', const TodoCard());
      case 'progress':
        return _hidden.contains('progress') ? const SizedBox.shrink() : _editable('progress', ProgressCard(completedCount: _completed, totalCount: _total));
      default:
        return const SizedBox.shrink();
    }
  }

  List<Widget> _renderBlocks(bool showDate, bool showWeather) {
    final visible = _order.where((id) => !_hidden.contains(id)).toList();
    final widgets = <Widget>[];
    for (int i = 0; i < visible.length; i++) {
      final id = visible[i];
      if (_half.contains(id) && i + 1 < visible.length && _half.contains(visible[i + 1])) {
        widgets.add(Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: _block(id, showDate, showWeather)),
          const SizedBox(width: 8),
          Expanded(child: _block(visible[i + 1], showDate, showWeather)),
        ]));
        i++;
      } else if (_half.contains(id)) {
        widgets.add(Row(children: [Expanded(child: _block(id, showDate, showWeather)), const SizedBox(width: 8), const Expanded(child: SizedBox())]));
      } else {
        widgets.add(_block(id, showDate, showWeather));
      }
      widgets.add(const SizedBox(height: 12));
    }
    return widgets;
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
        centerTitle: false,
        title: const Text('LifeHub'),
        actions: _editing
            ? [
                IconButton.filled(
                  onPressed: _showAddSheet,
                  style: IconButton.styleFrom(backgroundColor: Colors.black54, foregroundColor: Colors.white),
                  icon: const Icon(Icons.add),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => setState(() => _editing = false),
                  style: FilledButton.styleFrom(backgroundColor: Colors.black87, foregroundColor: Colors.white),
                  child: const Text('完了'),
                ),
                const SizedBox(width: 8),
              ]
            : const [],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_editing)
                ReorderableListView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  buildDefaultDragHandles: false,
                  proxyDecorator: (child, index, animation) => Material(
                    color: Colors.transparent,
                    elevation: 8,
                    borderRadius: BorderRadius.circular(20),
                    clipBehavior: Clip.antiAlias,
                    child: child,
                  ),
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) newIndex--;
                      final item = _order.removeAt(oldIndex);
                      _order.insert(newIndex, item);
                    });
                    _saveLayout();
                  },
                  children: [
                    for (int i = 0; i < _order.length; i++)
                      ReorderableDelayedDragStartListener(
                        key: ValueKey(_order[i]),
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _half.contains(_order[i])
                              ? Row(children: [Expanded(child: _block(_order[i], showDate, showWeather)), const SizedBox(width: 8), const Expanded(child: SizedBox())])
                              : _block(_order[i], showDate, showWeather),
                        ),
                      ),
                  ],
                )
              else
                ..._renderBlocks(showDate, showWeather),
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


class _BananaHandlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    final rect = Rect.fromCircle(center: Offset(size.width * 0.15, size.height * 0.15), radius: size.width * 0.72);
    canvas.drawArc(rect, 0.15, 1.25, false, paint);
    final border = Paint()
      ..color = Colors.black.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0.15, 1.25, false, border);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
