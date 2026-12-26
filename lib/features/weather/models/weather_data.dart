class WeatherData {
  final String locationName;
  final String weatherDescription;
  final String weatherIcon;
  final int currentTemperature;
  final int highTemperature;
  final int lowTemperature;

  final List<HourlyWeatherData> hourlyForecast;

  const WeatherData({
    required this.locationName,
    required this.weatherDescription,
    required this.weatherIcon,
    required this.currentTemperature,
    required this.highTemperature,
    required this.lowTemperature,
    required this.hourlyForecast,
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
