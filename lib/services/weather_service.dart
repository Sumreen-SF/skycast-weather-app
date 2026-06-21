// lib/services/weather_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';

class WeatherService {
  // ─────────────────────────────────────────────────
  // 🔑  REPLACE WITH YOUR OWN KEY FROM openweathermap.org
  static const String _apiKey = const String.fromEnvironment('OPENWEATHER_API_KEY');
  // ─────────────────────────────────────────────────

  static const String _base = 'https://api.openweathermap.org/data/2.5';

  Future<WeatherData> fetchByCity(String city) async {
    final current = await _getJson('$_base/weather?q=$city&appid=$_apiKey&units=metric');
    return _build(current);
  }

  Future<WeatherData> fetchByCoords(double lat, double lon) async {
    final current = await _getJson('$_base/weather?lat=$lat&lon=$lon&appid=$_apiKey&units=metric');
    return _build(current);
  }

  Future<WeatherData> _build(Map<String, dynamic> current) async {
    final lat = (current['coord']['lat'] as num).toDouble();
    final lon = (current['coord']['lon'] as num).toDouble();

    // Parallel requests for forecast and air quality
    final results = await Future.wait([
      _getJson('$_base/forecast?lat=$lat&lon=$lon&appid=$_apiKey&units=metric'),
      _getJson('$_base/air_pollution?lat=$lat&lon=$lon&appid=$_apiKey'),
    ]);

    final forecastData = results[0];
    final aqData = results[1];

    return WeatherData(
      cityName: current['name'] ?? 'Unknown',
      country: current['sys']['country'] ?? '',
      temperature: (current['main']['temp'] as num).toDouble(),
      feelsLike: (current['main']['feels_like'] as num).toDouble(),
      tempMin: (current['main']['temp_min'] as num).toDouble(),
      tempMax: (current['main']['temp_max'] as num).toDouble(),
      humidity: current['main']['humidity'] as int,
      windSpeed: (current['wind']['speed'] as num).toDouble(),
      description: current['weather'][0]['description'] ?? '',
      mainCondition: current['weather'][0]['main'] ?? '',
      icon: current['weather'][0]['icon'] ?? '01d',
      sunrise: current['sys']['sunrise'] as int,
      sunset: current['sys']['sunset'] as int,
      visibility: (current['visibility'] ?? 10000) as int,
      lat: lat,
      lon: lon,
      pressure: current['main']['pressure'] as int,
      hourlyForecast: _parseHourly(forecastData),
      dailyForecast: _parseDaily(forecastData),
      airQuality: _parseAQ(aqData),
    );
  }

  List<HourlyForecast> _parseHourly(Map<String, dynamic> data) {
    final list = data['list'] as List;
    return list.take(24).map((item) {
      return HourlyForecast(
        time: DateTime.fromMillisecondsSinceEpoch((item['dt'] as int) * 1000),
        temperature: (item['main']['temp'] as num).toDouble(),
        condition: item['weather'][0]['description'] ?? '',
        icon: item['weather'][0]['icon'] ?? '01d',
        pop: ((item['pop'] ?? 0) as num).toDouble(),
      );
    }).toList();
  }

  List<DailyForecast> _parseDaily(Map<String, dynamic> data) {
    final list = data['list'] as List;
    final Map<String, List<dynamic>> grouped = {};

    for (var item in list) {
      final date = DateTime.fromMillisecondsSinceEpoch((item['dt'] as int) * 1000);
      final key = '${date.year}-${date.month}-${date.day}';
      grouped.putIfAbsent(key, () => []).add(item);
    }

    return grouped.entries.take(7).map((entry) {
      final items = entry.value;
      final temps = items.map((i) => (i['main']['temp'] as num).toDouble()).toList();
      final midday = items[items.length ~/ 2];
      final date = DateTime.fromMillisecondsSinceEpoch((items[0]['dt'] as int) * 1000);

      return DailyForecast(
        date: date,
        tempMax: temps.reduce((a, b) => a > b ? a : b),
        tempMin: temps.reduce((a, b) => a < b ? a : b),
        condition: midday['weather'][0]['description'] ?? '',
        mainCondition: midday['weather'][0]['main'] ?? '',
        icon: midday['weather'][0]['icon'] ?? '01d',
        pop: ((midday['pop'] ?? 0) as num).toDouble(),
      );
    }).toList();
  }

  AirQuality? _parseAQ(Map<String, dynamic> data) {
    try {
      final item = data['list'][0];
      return AirQuality(
        aqi: item['main']['aqi'] as int,
        pm25: (item['components']['pm2_5'] as num).toDouble(),
        pm10: (item['components']['pm10'] as num).toDouble(),
        no2: (item['components']['no2'] as num).toDouble(),
        o3: (item['components']['o3'] as num).toDouble(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> _getJson(String url) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('API error ${response.statusCode}: ${response.body}');
  }
}