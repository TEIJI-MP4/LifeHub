import 'package:flutter/material.dart';

import '../models/weather_data.dart';

class WeatherHourlyCard extends StatelessWidget {
  final List<HourlyWeatherData> hourlyForecast;

  const WeatherHourlyCard({
    super.key,
    required this.hourlyForecast,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          '1時間ごとの天気',
          style: textTheme.titleMedium,
        ),

        const SizedBox(height: 16),

        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: hourlyForecast.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: 20),

            itemBuilder: (context, index) {
              final weather =
                  hourlyForecast[index];

              return SizedBox(
                width: 56,
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${weather.time.hour}:00',
                      style: textTheme.bodyMedium,
                    ),

                    Icon(
                      _getIcon(weather.weatherIcon),
                      size: 28,
                      color: _getIconColor(
                        weather.weatherIcon,
                      ),
                    ),

                    Text(
                      '${weather.temperature}°',
                      style: textTheme.titleMedium,
                    ),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.water_drop_outlined,
                          size: 14,
                          color: colorScheme.primary,
                        ),

                        const SizedBox(width: 2),

                        Text(
                          '${weather.precipitationProbability}%',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  IconData _getIcon(String icon) {
    return switch (icon) {
      '☀️' => Icons.wb_sunny_outlined,
      '🌤️' => Icons.cloud_queue_outlined,
      '☁️' => Icons.cloud_outlined,
      '🌫️' => Icons.foggy,
      '🌦️' => Icons.water_drop_outlined,
      '🌧️' => Icons.water_drop_outlined,
      '🌨️' => Icons.ac_unit_outlined,
      '⛈️' => Icons.thunderstorm_outlined,
      _ => Icons.cloud_outlined,
    };
  }

  Color _getIconColor(String icon) {
    return switch (icon) {
      '☀️' => Colors.orange.shade400,
      '🌤️' => Colors.blueGrey.shade400,
      '☁️' => Colors.blueGrey.shade500,
      '🌫️' => Colors.blueGrey.shade400,
      '🌦️' => Colors.blue.shade400,
      '🌧️' => Colors.blue.shade400,
      '🌨️' => Colors.lightBlue.shade300,
      '⛈️' => Colors.deepPurple.shade400,
      _ => Colors.blueGrey.shade400,
    };
  }
}
