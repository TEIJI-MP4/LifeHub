import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../models/weather_data.dart';

class WeatherService {
  Future<List<FavoriteLocation>> searchPlaces(String query) async {
    final variants = <String>{query, if (!query.endsWith('市')) '$query市', query.replaceAll(RegExp(r'[市区町村]$'), '')};
    final seen = <String>{};
    final places = <FavoriteLocation>[];
    for (final variant in variants) {
      final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
        'name': variant, 'count': '10', 'language': 'ja', 'format': 'json',
      });
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) continue;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      for (final r in (data['results'] as List?) ?? []) {
        final name = [r['name'], r['admin1']].where((e) => e != null && '$e'.isNotEmpty).join('・');
        if (seen.add(name)) {
          places.add(FavoriteLocation(name: name, latitude: (r['latitude'] as num).toDouble(), longitude: (r['longitude'] as num).toDouble()));
        }
      }
    }
    return places;
  }

  Future<String?> currentCityName() async {
    try {
      final pos = await _getCurrentPosition();
      final uri = Uri.https('api.bigdatacloud.net', '/data/reverse-geocode-client', {
        'latitude': pos.latitude.toString(),
        'longitude': pos.longitude.toString(),
        'localityLanguage': 'ja',
      });
      final res = await http.get(uri).timeout(const Duration(seconds: 8));
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final city = (data['city'] ?? data['locality']) as String?;
      return (city == null || city.isEmpty) ? null : city;
    } catch (_) {
      return null;
    }
  }

  Future<WeatherData> fetchWeather(
    String locationName, {
    double? latitude,
    double? longitude,
  }) async {
    if (latitude != null && longitude != null) {
      return _fetchWeatherFromApi(locationName: locationName, latitude: latitude, longitude: longitude);
    }
    // 現在地の場合はGPSから位置を取得
    if (locationName == '現在地') {
      final position = await _getCurrentPosition();

      return _fetchWeatherFromApi(
        locationName: '現在地',
        latitude: position.latitude,
        longitude: position.longitude,
      );
    }

    // 「大学」「自宅」はまだ位置を登録していないので、
    // 現時点ではエラーにする。
    throw Exception(
      '$locationName の位置情報が登録されていません。',
    );
  }

  /// 現在の端末位置を取得
  Future<Position> _getCurrentPosition() async {
    // 位置情報サービスがONか確認
    final serviceEnabled =
        await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception(
        '位置情報サービスが無効になっています。',
      );
    }

    // 現在の権限を確認
    LocationPermission permission =
        await Geolocator.checkPermission();

    // 権限が拒否されている場合は要求
    if (permission == LocationPermission.denied) {
      permission =
          await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        throw Exception(
          '位置情報の使用が許可されていません。',
        );
      }
    }

    // 永続的に拒否されている場合
    if (permission ==
        LocationPermission.deniedForever) {
      throw Exception(
        '位置情報の使用が拒否されています。'
        'ブラウザの設定から許可してください。',
      );
    }

    // 現在位置を取得（天気には中精度で十分。長く待たせない）
    return Geolocator.getCurrentPosition(
      locationSettings:
          const LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: Duration(seconds: 5),
      ),
    );
  }

  /// Open-Meteoから天気を取得
  Future<WeatherData> _fetchWeatherFromApi({
    required String locationName,
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),

        // 現在の天気
        'current':
            'temperature_2m,weather_code',

        // 24時間分の予報
        'hourly':
            'temperature_2m,precipitation_probability,weather_code',

        // 今日の最高・最低気温
        'daily':
            'temperature_2m_max,temperature_2m_min,weather_code,precipitation_probability_max',

        // 現地時間に変換
        'timezone': 'auto',

        // 今日＋翌日のデータを取得
        'forecast_days': '14',
      },
    );

    final response = await http
        .get(uri)
        .timeout(const Duration(seconds: 8));

    if (response.statusCode != 200) {
      throw Exception(
        '天気情報の取得に失敗しました。'
        '(${response.statusCode})',
      );
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body);

    final current =
        data['current'] as Map<String, dynamic>;

    final hourly =
        data['hourly'] as Map<String, dynamic>;

    final daily =
        data['daily'] as Map<String, dynamic>;

    // 現在気温
    final currentTemperature =
        (current['temperature_2m'] as num)
            .round();

    // 現在の天気コード
    final currentWeatherCode =
        current['weather_code'] as int;

    // 最高・最低気温
    final highTemperature =
        (daily['temperature_2m_max'][0] as num)
            .round();

    final lowTemperature =
        (daily['temperature_2m_min'][0] as num)
            .round();

    // 時間ごとのデータ
    final times =
        hourly['time'] as List<dynamic>;

    final temperatures =
        hourly['temperature_2m']
            as List<dynamic>;

    final precipitation =
        hourly['precipitation_probability']
            as List<dynamic>;

    final weatherCodes =
        hourly['weather_code']
            as List<dynamic>;

    final now = DateTime.now();

    final hourlyForecast =
        <HourlyWeatherData>[];

    // 現在時刻以降の24時間を取得
    for (int i = 0;
        i < times.length;
        i++) {
      final time =
          DateTime.parse(times[i] as String);

      if (time.isBefore(now)) {
        continue;
      }

      hourlyForecast.add(
        HourlyWeatherData(
          time: time,
          weatherIcon:
              _weatherCodeToIcon(
            weatherCodes[i] as int,
          ),
          temperature:
              (temperatures[i] as num)
                  .round(),
          precipitationProbability:
              (precipitation[i] as num)
                  .round(),
        ),
      );

      if (hourlyForecast.length >= 24) {
        break;
      }
    }

    return WeatherData(
      locationName: locationName,
      weatherDescription:
          _weatherCodeToDescription(
        currentWeatherCode,
      ),
      weatherIcon:
          _weatherCodeToIcon(
        currentWeatherCode,
      ),
      currentTemperature:
          currentTemperature,
      highTemperature:
          highTemperature,
      lowTemperature:
          lowTemperature,
      hourlyForecast:
          hourlyForecast,
      dailyForecast: [
        for (int i = 0; i < (daily['time'] as List).length; i++)
          DailyWeatherData(
            date: DateTime.parse(daily['time'][i] as String),
            weatherIcon: _weatherCodeToIcon(daily['weather_code'][i] as int),
            highTemperature: (daily['temperature_2m_max'][i] as num).round(),
            lowTemperature: (daily['temperature_2m_min'][i] as num).round(),
            precipitationProbability: ((daily['precipitation_probability_max'][i] as num?) ?? 0).round(),
            morningIcon: _iconAtHour(times, weatherCodes, i, 8),
            noonIcon: _iconAtHour(times, weatherCodes, i, 13),
            nightIcon: _iconAtHour(times, weatherCodes, i, 20),
          ),
      ],
    );
  }

  String _iconAtHour(List<dynamic> times, List<dynamic> codes, int dayIndex, int hour) {
    final idx = dayIndex * 24 + hour;
    if (idx < 0 || idx >= codes.length) return '';
    return _weatherCodeToIcon(codes[idx] as int);
  }

  /// WMO Weather interpretation codes
  String _weatherCodeToDescription(
    int code,
  ) {
    if (code == 0) {
      return '快晴';
    }

    if (code == 1 ||
        code == 2) {
      return '晴れ';
    }

    if (code == 3) {
      return '曇り';
    }

    if (code == 45 ||
        code == 48) {
      return '霧';
    }

    if (code >= 51 &&
        code <= 57) {
      return '霧雨';
    }

    if (code >= 61 &&
        code <= 67) {
      return '雨';
    }

    if (code >= 71 &&
        code <= 77) {
      return '雪';
    }

    if (code >= 80 &&
        code <= 82) {
      return 'にわか雨';
    }

    if (code >= 85 &&
        code <= 86) {
      return 'にわか雪';
    }

    if (code >= 95 &&
        code <= 99) {
      return '雷雨';
    }

    return '不明';
  }

  String _weatherCodeToIcon(
    int code,
  ) {
    if (code == 0) {
      return '☀️';
    }

    if (code == 1 ||
        code == 2) {
      return '🌤️';
    }

    if (code == 3) {
      return '☁️';
    }

    if (code == 45 ||
        code == 48) {
      return '🌫️';
    }

    if (code >= 51 &&
        code <= 57) {
      return '🌦️';
    }

    if (code >= 61 &&
        code <= 67) {
      return '🌧️';
    }

    if (code >= 71 &&
        code <= 77) {
      return '🌨️';
    }

    if (code >= 80 &&
        code <= 82) {
      return '🌦️';
    }

    if (code >= 85 &&
        code <= 86) {
      return '🌨️';
    }

    if (code >= 95 &&
        code <= 99) {
      return '⛈️';
    }

    return '❓';
  }
}
