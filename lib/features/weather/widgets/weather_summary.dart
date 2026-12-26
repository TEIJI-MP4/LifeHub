import 'package:flutter/material.dart';

import '../models/weather_data.dart';

class WeatherSummary extends StatelessWidget {
  final WeatherData weather;

  const WeatherSummary({
    super.key,
    required this.weather,
  });

  static const _icons = {
    '☀️': Icons.wb_sunny_outlined,
    '🌤️': Icons.cloud_queue_outlined,
    '☁️': Icons.cloud_outlined,
    '🌫️': Icons.foggy,
    '🌦️': Icons.water_drop_outlined,
    '🌧️': Icons.water_drop_outlined,
    '🌨️': Icons.ac_unit_outlined,
    '⛈️': Icons.thunderstorm_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = _icons[weather.weatherIcon] ??
        Icons.wb_sunny_outlined;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          weather.locationName,
          style: theme.textTheme.titleMedium,
        ),

        const SizedBox(height: 20),

        Row(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: _iconColor(weather.weatherIcon),
            ),

            const SizedBox(width: 24),

            Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  '${weather.currentTemperature}°',
                  style: theme.textTheme.displaySmall?.copyWith(color: theme.textTheme.titleLarge?.color, fontWeight: FontWeight.w700),
                ),

                Text(
                  weather.weatherDescription,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 20),

        Center(
          child: Text(
            '最高 ${weather.highTemperature}°  /  '
            '最低 ${weather.lowTemperature}°',
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  Color _iconColor(String icon) {
    switch (icon) {
      case '☀️':
        return Colors.orange.shade400;

      case '🌤️':
      case '☁️':
      case '🌫️':
        return Colors.blueGrey.shade400;

      case '🌦️':
      case '🌧️':
        return Colors.blue.shade400;

      case '🌨️':
        return Colors.lightBlue.shade300;

      case '⛈️':
        return Colors.deepPurple.shade400;

      default:
        return Colors.orange.shade400;
    }
  }
}
