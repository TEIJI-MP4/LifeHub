class WeatherData {
  final String locationName;
  final String weatherDescription;
  final String weatherIcon;
  final int currentTemperature;
  final int highTemperature;
  final int lowTemperature;

  final List<HourlyWeatherData> hourlyForecast;
  final List<DailyWeatherData> dailyForecast;

  const WeatherData({
    required this.locationName,
    required this.weatherDescription,
    required this.weatherIcon,
    required this.currentTemperature,
    required this.highTemperature,
    required this.lowTemperature,
    required this.hourlyForecast,
    this.dailyForecast = const [],
  });
}

class HourlyWeatherData {
  final DateTime time;
  final String weatherIcon;
  final int temperature;
  final int precipitationProbability;

  const HourlyWeatherData({
    required this.time,
    required this.weatherIcon,
    required this.temperature,
    required this.precipitationProbability,
  });
}

class FavoriteLocation {
  final String name;

  final double? latitude;
  final double? longitude;

  const FavoriteLocation({
    required this.name,
    this.latitude,
    this.longitude,
  });
}

class DailyWeatherData {
  final DateTime date;
  final String weatherIcon;
  final int highTemperature;
  final int lowTemperature;
  final int precipitationProbability;
  final String morningIcon;
  final String noonIcon;
  final String nightIcon;
  const DailyWeatherData({required this.date, required this.weatherIcon, required this.highTemperature, required this.lowTemperature, required this.precipitationProbability, this.morningIcon = '', this.noonIcon = '', this.nightIcon = ''});
}
