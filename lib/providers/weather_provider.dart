// lib/providers/weather_provider.dart

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';

enum WeatherStatus { initial, loading, loaded, error }

class WeatherProvider extends ChangeNotifier {
  final WeatherService _service = WeatherService();

  WeatherStatus status = WeatherStatus.initial;
  WeatherData? weather;
  String errorMessage = '';
  String lastCity = 'Lahore';
  bool isDarkMode = false;

  WeatherProvider() {
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    lastCity = prefs.getString('last_city') ?? 'Lahore';
    isDarkMode = prefs.getBool('dark_mode') ?? false;
    await fetchWeather(lastCity);
  }

  Future<void> fetchWeather(String city) async {
    status = WeatherStatus.loading;
    errorMessage = '';
    notifyListeners();
    try {
      weather = await _service.fetchByCity(city);
      lastCity = city;
      final prefs = await SharedPreferences.getInstance();
      prefs.setString('last_city', city);
      status = WeatherStatus.loaded;
    } catch (e) {
      errorMessage = 'Could not fetch weather for "$city". Check your API key or city name.';
      status = WeatherStatus.error;
    }
    notifyListeners();
  }

  Future<void> fetchCurrentLocation() async {
    status = WeatherStatus.loading;
    notifyListeners();
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        errorMessage = 'Location permission denied. Please enable in settings.';
        status = WeatherStatus.error;
        notifyListeners();
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      weather = await _service.fetchByCoords(pos.latitude, pos.longitude);
      lastCity = weather!.cityName;
      status = WeatherStatus.loaded;
    } catch (e) {
      errorMessage = 'Could not get your location: $e';
      status = WeatherStatus.error;
    }
    notifyListeners();
  }

  void toggleDarkMode() async {
    isDarkMode = !isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('dark_mode', isDarkMode);
    notifyListeners();
  }
}