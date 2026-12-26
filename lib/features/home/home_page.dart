import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../weather/models/weather_data.dart';
import '../weather/services/weather_service.dart';

import 'widgets/date_card.dart';
import 'widgets/todo_card.dart';
import 'widgets/weather_card.dart';
import 'widgets/quote_card.dart';
import 'widgets/schedule_card.dart';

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

class _HomePageState extends State<HomePage> {
  final WeatherService _weatherService =
      WeatherService();

  WeatherData? _weather;

  @override
  void initState() {
    super.initState();

    _loadWeather();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,

      appBar: AppBar(
        backgroundColor:
            Colors.transparent,

        surfaceTintColor:
            Colors.transparent,

        elevation: 0,

        title: const Text(
          'LifeHub',
        ),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding:
              const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.stretch,

            children: [
              IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: DateCard(
                        onTap:
                            widget.onDateTap,
                      ),
                    ),

                    const SizedBox(
                      width: 16,
                    ),

                    Expanded(
                      child: WeatherCard(
                        onTap:
                            widget.onWeatherTap,
                        weather:
                            _weather,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                height: 12,
              ),

              const QuoteCard(),

              const SizedBox(
                height: 16,
              ),

              ScheduleCard(
                onScheduleTap:
                    widget.onScheduleTap,
              ),

              const SizedBox(
                height: 16,
              ),

              const TodoCard(),

              const SizedBox(
                height: 80,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
