// lib/theme/weather_theme.dart

import 'package:flutter/material.dart';

class WeatherTheme {
  final List<Color> gradientColors;
  final Color accentColor;
  final Color cardColor;
  final Color textColor;
  final Color subtextColor;
  final String condition; // for animation selection
  final bool isDark;

  const WeatherTheme({
    required this.gradientColors,
    required this.accentColor,
    required this.cardColor,
    required this.textColor,
    required this.subtextColor,
    required this.condition,
    this.isDark = false,
  });

  static WeatherTheme fromCondition(String mainCondition, bool forceDark, {int? hour}) {
    final h = hour ?? DateTime.now().hour;
    final isNight = h < 6 || h >= 20;

    if (forceDark || isNight) {
      return nightTheme(mainCondition);
    }

    switch (mainCondition.toLowerCase()) {
      case 'clear':
        return sunny;
      case 'clouds':
        return cloudy;
      case 'rain':
      case 'drizzle':
        return rainy;
      case 'thunderstorm':
        return stormy;
      case 'snow':
        return snowy;
      case 'mist':
      case 'fog':
      case 'haze':
        return foggy;
      default:
        return sunny;
    }
  }

  static WeatherTheme nightTheme(String condition) {
    return const WeatherTheme(
      gradientColors: [Color(0xFF0A0E27), Color(0xFF1A1F4B), Color(0xFF0D1117)],
      accentColor: Color(0xFF7C8CF8),
      cardColor: Color(0x22FFFFFF),
      textColor: Colors.white,
      subtextColor: Color(0xAAFFFFFF),
      condition: 'night',
      isDark: true,
    );
  }

  static const sunny = WeatherTheme(
    gradientColors: [Color(0xFFFF9F43), Color(0xFFFF6B35), Color(0xFFFFCA28)],
    accentColor: Color(0xFFFF6B35),
    cardColor: Color(0x22FFFFFF),
    textColor: Colors.white,
    subtextColor: Color(0xCCFFFFFF),
    condition: 'sunny',
  );

  static const cloudy = WeatherTheme(
    gradientColors: [Color(0xFF667EEA), Color(0xFF8FA8D5), Color(0xFFB8C4E0)],
    accentColor: Color(0xFF667EEA),
    cardColor: Color(0x22FFFFFF),
    textColor: Colors.white,
    subtextColor: Color(0xCCFFFFFF),
    condition: 'cloudy',
  );

  static const rainy = WeatherTheme(
    gradientColors: [Color(0xFF2C3E50), Color(0xFF3D5A80), Color(0xFF4A6FA5)],
    accentColor: Color(0xFF4FC3F7),
    cardColor: Color(0x22FFFFFF),
    textColor: Colors.white,
    subtextColor: Color(0xAAFFFFFF),
    condition: 'rainy',
    isDark: true,
  );

  static const stormy = WeatherTheme(
    gradientColors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
    accentColor: Color(0xFFE94560),
    cardColor: Color(0x33FFFFFF),
    textColor: Colors.white,
    subtextColor: Color(0xAAFFFFFF),
    condition: 'stormy',
    isDark: true,
  );

  static const snowy = WeatherTheme(
    gradientColors: [Color(0xFFB8D4E8), Color(0xFFD6EAF8), Color(0xFFEBF5FB)],
    accentColor: Color(0xFF5DADE2),
    cardColor: Color(0x33FFFFFF),
    textColor: Color(0xFF1A3A5C),
    subtextColor: Color(0x99103050),
    condition: 'snowy',
  );

  static const foggy = WeatherTheme(
    gradientColors: [Color(0xFF6B7280), Color(0xFF9CA3AF), Color(0xFFD1D5DB)],
    accentColor: Color(0xFF374151),
    cardColor: Color(0x22FFFFFF),
    textColor: Colors.white,
    subtextColor: Color(0xCCFFFFFF),
    condition: 'foggy',
  );
}