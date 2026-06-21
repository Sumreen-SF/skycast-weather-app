// lib/models/weather_model.dart

class WeatherData {
  final String cityName;
  final String country;
  final double temperature;
  final double feelsLike;
  final double tempMin;
  final double tempMax;
  final int humidity;
  final double windSpeed;
  final String description;
  final String mainCondition;
  final String icon;
  final int sunrise;
  final int sunset;
  final int visibility;
  final double lat;
  final double lon;
  final int pressure;
  final List<HourlyForecast> hourlyForecast;
  final List<DailyForecast> dailyForecast;
  final AirQuality? airQuality;

  WeatherData({
    required this.cityName,
    required this.country,
    required this.temperature,
    required this.feelsLike,
    required this.tempMin,
    required this.tempMax,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.mainCondition,
    required this.icon,
    required this.sunrise,
    required this.sunset,
    required this.visibility,
    required this.lat,
    required this.lon,
    required this.pressure,
    this.hourlyForecast = const [],
    this.dailyForecast = const [],
    this.airQuality,
  });
}

class HourlyForecast {
  final DateTime time;
  final double temperature;
  final String condition;
  final String icon;
  final double pop; // probability of precipitation

  HourlyForecast({
    required this.time,
    required this.temperature,
    required this.condition,
    required this.icon,
    required this.pop,
  });
}

class DailyForecast {
  final DateTime date;
  final double tempMax;
  final double tempMin;
  final String condition;
  final String mainCondition;
  final String icon;
  final double pop;

  DailyForecast({
    required this.date,
    required this.tempMax,
    required this.tempMin,
    required this.condition,
    required this.mainCondition,
    required this.icon,
    required this.pop,
  });
}

class AirQuality {
  final int aqi;
  final double pm25;
  final double pm10;
  final double no2;
  final double o3;

  AirQuality({
    required this.aqi,
    required this.pm25,
    required this.pm10,
    required this.no2,
    required this.o3,
  });

  String get aqiLabel {
    switch (aqi) {
      case 1: return 'Good';
      case 2: return 'Fair';
      case 3: return 'Moderate';
      case 4: return 'Poor';
      case 5: return 'Very Poor';
      default: return 'Unknown';
    }
  }
}