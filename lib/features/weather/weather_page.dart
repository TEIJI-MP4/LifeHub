import 'package:flutter/material.dart';

import '../../shared/widgets/app_card.dart';

import 'models/weather_data.dart';

import 'services/weather_service.dart';

import 'widgets/favorite_location_card.dart';

import 'widgets/weather_hourly_card.dart';

import 'widgets/weather_summary.dart';


class WeatherPage
    extends StatefulWidget {

  final VoidCallback onBack;


  const WeatherPage({
    super.key,

    required this.onBack,
  });


  @override
  State<WeatherPage> createState() =>
      _WeatherPageState();
}


class _WeatherPageState
    extends State<WeatherPage> {

  final WeatherService
      _weatherService =
      WeatherService();


  final List<FavoriteLocation>
      _favoriteLocations = [

    const FavoriteLocation(
      name: '現在地',
    ),

    const FavoriteLocation(
      name: '大学',
    ),

    const FavoriteLocation(
      name: '自宅',
    ),
  ];


  int _selectedLocationIndex =
      0;


  WeatherData? _weather;


  bool _isLoading =
      true;


  String? _errorMessage;


  @override
  void initState() {
    super.initState();

    _loadWeather();
  }


  Future<void> _loadWeather() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final location =
        _favoriteLocations[_selectedLocationIndex];

    try {
      final weather = await _weatherService.fetchWeather(
        location.name,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _weather = weather;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _weather = null;
        _isLoading = false;
        _errorMessage = error.toString().replaceFirst(
          'Exception: ',
          '',
        );
      });
    }
  }


  void _selectLocation(
    int index,
  ) {

    if (index ==
        _selectedLocationIndex) {
      return;
    }


    setState(() {

      _selectedLocationIndex =
          index;
    });


    _loadWeather();
  }


  @override
  Widget build(
    BuildContext context,
  ) {

    final theme =
        Theme.of(context);


    return Scaffold(

      backgroundColor:
          Colors.transparent,


      appBar: AppBar(

        backgroundColor:
            Colors.transparent,


        surfaceTintColor:
            Colors.transparent,


        elevation: 0,


        leading:
            IconButton(

          icon: const Icon(
            Icons.arrow_back,
          ),


          onPressed:
              widget.onBack,
        ),


        title: const Text(
          '天気',
        ),
      ),


      body: _isLoading

          ? const Center(

              child:
                  CircularProgressIndicator(),
            )


          : _weather == null

              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _errorMessage ??
                              '天気情報を取得できませんでした',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: _loadWeather,
                          child: const Text('もう一度試す'),
                        ),
                      ],
                    ),
                  ),
                )


              : ListView(

                  padding:
                      const EdgeInsets.all(
                    16,
                  ),


                  children: [

                    AppCard(

                      child:
                          FavoriteLocationCard(

                        locations:
                            _favoriteLocations,


                        selectedIndex:
                            _selectedLocationIndex,


                        onSelected:
                            _selectLocation,
                      ),
                    ),


                    const SizedBox(
                      height: 16,
                    ),


                    AppCard(

                      child:
                          WeatherSummary(

                        weather:
                            _weather!,
                      ),
                    ),


                    const SizedBox(
                      height: 16,
                    ),


                    AppCard(

                      child:
                          WeatherHourlyCard(

                        hourlyForecast:
                            _weather!
                                .hourlyForecast,
                      ),
                    ),


                    const SizedBox(height: 16),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('2週間天気', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          for (final day in _weather!.dailyForecast)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  SizedBox(width: 86, child: Text('${day.date.month}/${day.date.day} (${['月','火','水','木','金','土','日'][day.date.weekday - 1]})')),
                                  Text(day.weatherIcon),
                                  const Spacer(),
                                  Text('${day.precipitationProbability}%'),
                                  const SizedBox(width: 16),
                                  Text('${day.lowTemperature}° / ${day.highTemperature}°'),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 80,
                    ),
                  ],
                ),
    );
  }
}
