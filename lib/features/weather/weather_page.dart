import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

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


  List<FavoriteLocation> _favoriteLocations = [
    const FavoriteLocation(name: '現在地'),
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

    _loadLocations();
  }

  Future<void> _loadLocations() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('weather_locations') ?? [];
    if (mounted && saved.isNotEmpty) {
      setState(() {
        _favoriteLocations = [const FavoriteLocation(name: '現在地'), for (final item in saved) FavoriteLocation(name: jsonDecode(item)['name'], latitude: (jsonDecode(item)['latitude'] as num).toDouble(), longitude: (jsonDecode(item)['longitude'] as num).toDouble())];
      });
    }
    _loadWeather();
  }

  Future<void> _addLocation() async {
    final controller = TextEditingController();
    List<FavoriteLocation> results = [];
    await showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (sheetContext) => StatefulBuilder(builder: (context, setSheet) => SafeArea(child: Padding(padding: const EdgeInsets.all(16), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text('場所を追加', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 12),
      Row(children: [Expanded(child: TextField(controller: controller, decoration: const InputDecoration(hintText: '市区町村名で検索'))), IconButton(icon: const Icon(Icons.search), onPressed: () async { final found = await _weatherService.searchPlaces(controller.text.trim()); setSheet(() => results = found); })]),
      for (final place in results) ListTile(title: Text(place.name), leading: const Icon(Icons.place_outlined), onTap: () async {
        setState(() { _favoriteLocations = [..._favoriteLocations, place]; _selectedLocationIndex = _favoriteLocations.length - 1; });
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('weather_locations', [for (final loc in _favoriteLocations.skip(1)) jsonEncode({'name': loc.name, 'latitude': loc.latitude, 'longitude': loc.longitude})]);
        if (sheetContext.mounted) Navigator.pop(sheetContext);
        _loadWeather();
      }),
    ])))));
  }


  Future<void> _deleteSelectedLocation() async {
    if (_selectedLocationIndex == 0) return;
    setState(() {
      _favoriteLocations.removeAt(_selectedLocationIndex);
      _selectedLocationIndex = 0;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('weather_locations', [for (final loc in _favoriteLocations.skip(1)) jsonEncode({'name': loc.name, 'latitude': loc.latitude, 'longitude': loc.longitude})]);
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
      final weather = await _weatherService.fetchWeather(_selectedLocationIndex == 0 ? '現在地' : location.name, latitude: location.latitude, longitude: location.longitude);

      if (!mounted) {
        return;
      }

      setState(() {
        _weather = weather;
        _isLoading = false;
      });
      if (_selectedLocationIndex == 0) {
        final city = await _weatherService.currentCityName();
        if (mounted && city != null) {
          setState(() => _favoriteLocations[0] = FavoriteLocation(name: '現在地（$city）'));
        }
      }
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


        title: const Text('天気'),
        actions: [IconButton(onPressed: _addLocation, icon: const Icon(Icons.add))],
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


                    if (_selectedLocationIndex > 0)
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD92D20), foregroundColor: Colors.white),
                          onPressed: _deleteSelectedLocation,
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('この地点を削除'),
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
                          Text('2週間天気（朝・昼・夜）', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          for (final day in _weather!.dailyForecast)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  SizedBox(width: 86, child: Text('${day.date.month}/${day.date.day} (${['月','火','水','木','金','土','日'][day.date.weekday - 1]})')),
                                  Text('${day.morningIcon} ${day.noonIcon} ${day.nightIcon}', style: const TextStyle(fontSize: 18)),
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
