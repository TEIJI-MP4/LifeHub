import 'package:flutter/material.dart';

import '../../../shared/widgets/app_card.dart';
import '../../weather/models/weather_data.dart';

class WeatherCard extends StatelessWidget {
  final VoidCallback onTap;
  final WeatherData? weather;

  const WeatherCard({
    super.key,
    required this.onTap,
    this.weather,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return AppCard(
      padding: EdgeInsets.zero,

      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            mainAxisAlignment:
                MainAxisAlignment.center,

            children: [
              Text(
                '天気',
                style: textTheme.bodyMedium,
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  Text(
                    weather?.weatherIcon ?? '🌤️',
                    style: const TextStyle(
                      fontSize: 30,
                    ),
                  ),

                  const SizedBox(width: 8),

                  Text(
                    weather?.weatherDescription ?? '取得中...',
                    style: textTheme.titleMedium,
                  ),
                ],
              ),

              const SizedBox(height: 4),

              Row(
                crossAxisAlignment:
                    CrossAxisAlignment.baseline,

                textBaseline:
                    TextBaseline.alphabetic,

                children: [
                  Text(
                    weather == null
                        ? '--°'
                        : '${weather!.currentTemperature}°',

                    style:
                        textTheme.headlineMedium,
                  ),

                  const SizedBox(width: 8),

                  Text(
                    weather == null
                        ? '最高 --°'
                        : '最高 ${weather!.highTemperature}°',

                    style:
                        textTheme.bodyMedium,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
