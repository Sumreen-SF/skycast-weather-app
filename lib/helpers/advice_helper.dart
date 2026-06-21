// lib/helpers/advice_helper.dart

import '../models/weather_model.dart';

class OutfitAdvice {
  final String emoji;
  final String title;
  final List<String> tips;
  final String urgencyColor; // 'green', 'yellow', 'red'

  const OutfitAdvice({
    required this.emoji,
    required this.title,
    required this.tips,
    required this.urgencyColor,
  });
}

class StudentAlert {
  final String emoji;
  final String headline;
  final List<String> actions;
  final bool isUrgent;

  const StudentAlert({
    required this.emoji,
    required this.headline,
    required this.actions,
    this.isUrgent = false,
  });
}

class AdviceHelper {
  static OutfitAdvice getOutfitAdvice(WeatherData w) {
    final temp = w.temperature;
    final cond = w.mainCondition.toLowerCase();
    final hour = DateTime.now().hour;
    final isAfternoon = hour >= 12 && hour <= 16;

    // ─── Thunderstorm ────────────────────────────────
    if (cond == 'thunderstorm') {
      return const OutfitAdvice(
        emoji: '⛈️',
        title: 'Storm Warning — Stay Indoors',
        tips: [
          'Avoid going outside if possible',
          'Wear waterproof jacket and boots',
          'Unplug electronics at home',
          'Do not stand under trees',
        ],
        urgencyColor: 'red',
      );
    }

    // ─── Snow ────────────────────────────────────────
    if (cond == 'snow') {
      return const OutfitAdvice(
        emoji: '❄️',
        title: 'Bundle Up — Snow Day',
        tips: [
          'Wear a warm winter coat and gloves',
          'Thermal inner layer recommended',
          'Waterproof boots to stay dry',
          'Roads may be icy — drive carefully',
        ],
        urgencyColor: 'yellow',
      );
    }

    // ─── Rain ────────────────────────────────────────
    if (cond == 'rain' || cond == 'drizzle') {
      return OutfitAdvice(
        emoji: '🌧️',
        title: 'Rainy Day — Come Prepared',
        tips: [
          'Carry an umbrella — essential today',
          temp < 20
              ? 'Layer up with a hoodie or jacket'
              : 'Light rain jacket is enough',
          'Wear closed shoes — puddles ahead',
          'Roads may be slippery — leave earlier',
        ],
        urgencyColor: 'yellow',
      );
    }

    // ─── Hot & Sunny (>35°C) ─────────────────────────
    if (temp >= 35 && cond == 'clear') {
      return OutfitAdvice(
        emoji: '🔥',
        title: 'Extreme Heat — Take Care',
        tips: [
          'Wear loose, light-colored cotton clothes',
          'Sunscreen SPF 50+ is a must',
          'Carry a water bottle — stay hydrated',
          isAfternoon ? '🚫 Avoid outdoor activity right now (peak heat)' : 'Best outdoor time: before 10 AM or after 5 PM',
          'Sunglasses and a cap recommended',
        ],
        urgencyColor: 'red',
      );
    }

    // ─── Warm & Sunny (25–35°C) ──────────────────────
    if (temp >= 25 && cond == 'clear') {
      return OutfitAdvice(
        emoji: '☀️',
        title: 'Warm & Sunny',
        tips: [
          'Light cotton or linen clothes ideal',
          'Sunglasses and sunscreen recommended',
          isAfternoon ? 'Avoid outdoors 12–3 PM if possible' : 'Great morning for outdoor activity',
          'Drink extra water today',
        ],
        urgencyColor: 'green',
      );
    }

    // ─── Mild (15–25°C) ──────────────────────────────
    if (temp >= 15) {
      return OutfitAdvice(
        emoji: '🌤️',
        title: 'Comfortable Weather',
        tips: [
          'T-shirt with a light layer works well',
          'Jeans or casual pants — comfortable day',
          'Great weather for outdoor activities',
          cond == 'clouds' ? 'Slight chance of rain — pocket umbrella handy' : 'Enjoy the day!',
        ],
        urgencyColor: 'green',
      );
    }

    // ─── Cool (8–15°C) ───────────────────────────────
    if (temp >= 8) {
      return OutfitAdvice(
        emoji: '🧥',
        title: 'Cool Day — Layer Up',
        tips: [
          'Medium-weight jacket or sweater needed',
          'Long pants and closed shoes',
          'Scarf optional but nice to have',
          'Warm drink before heading out!',
        ],
        urgencyColor: 'yellow',
      );
    }

    // ─── Cold (<8°C) ─────────────────────────────────
    return OutfitAdvice(
      emoji: '🧣',
      title: 'Cold Outside — Dress Warmly',
      tips: [
        'Heavy coat, gloves, and beanie essential',
        'Thermal layers recommended',
        'Warm boots if available',
        'Keep your commute short if possible',
      ],
      urgencyColor: 'red',
    );
  }

  // ─────────────────────────────────────────────────────────
  // Student Routine Weather Alerts
  // ─────────────────────────────────────────────────────────
  static List<StudentAlert> getStudentAlerts(WeatherData w) {
    final List<StudentAlert> alerts = [];
    final temp = w.temperature;
    final cond = w.mainCondition.toLowerCase();
    final hour = DateTime.now().hour;

    // Check tomorrow's forecast
    DailyForecast? tomorrow;
    if (w.dailyForecast.length > 1) {
      tomorrow = w.dailyForecast[1];
    }

    // Morning commute alert (5 AM – 9 AM)
    if (hour >= 5 && hour <= 9) {
      if (cond == 'rain' || cond == 'drizzle' || cond == 'thunderstorm') {
        alerts.add(const StudentAlert(
          emoji: '🚌',
          headline: 'Leave 20 min earlier today!',
          actions: [
            'Rain detected during university hours',
            'Carry umbrella — roads may be slow',
            'Allow extra travel time',
          ],
          isUrgent: true,
        ));
      }
      if (temp >= 38) {
        alerts.add(const StudentAlert(
          emoji: '🌡️',
          headline: 'Extreme heat this morning',
          actions: [
            'Carry water to class',
            'Best outdoor activity: after 6 PM',
            'Wear breathable fabric to university',
          ],
          isUrgent: true,
        ));
      }
    }

    // Evening study/outdoor suggestion
    if (hour >= 14 && hour <= 18) {
      final sunsetHour = DateTime.fromMillisecondsSinceEpoch(w.sunset * 1000).hour;
      if (temp >= 30) {
        alerts.add(StudentAlert(
          emoji: '📚',
          headline: 'Best outdoor study time: 6–8 PM',
          actions: [
            'Temperature will drop after sunset (~${sunsetHour}:00)',
            'Campus gardens ideal in the evening',
            'Stay indoors during peak heat (now)',
          ],
        ));
      } else if (cond == 'clear' || cond == 'clouds') {
        alerts.add(const StudentAlert(
          emoji: '🏃',
          headline: 'Perfect time for campus activity',
          actions: [
            'Weather is comfortable right now',
            'Good time for outdoor study breaks',
            'Library vs. outdoor — your call!',
          ],
        ));
      }
    }

    // Tomorrow alert
    if (tomorrow != null) {
      final tCond = tomorrow.mainCondition.toLowerCase();
      if (tCond == 'rain' || tCond == 'thunderstorm') {
        alerts.add(const StudentAlert(
          emoji: '🌧️',
          headline: 'Rain expected tomorrow morning',
          actions: [
            'Pack umbrella tonight before sleeping',
            'Wear waterproof shoes tomorrow',
            'Check class schedule — might go online',
          ],
          isUrgent: false,
        ));
      }
      if (tomorrow.tempMax >= 38) {
        alerts.add(StudentAlert(
          emoji: '☀️',
          headline: 'Hot day tomorrow (${tomorrow.tempMax.round()}°C)',
          actions: [
            'Prepare extra water tonight',
            'Set alarm 20 min earlier to beat heat',
            'Light clothing for tomorrow',
          ],
        ));
      }
    }

    // Hydration reminder for Lahore summers
    if (temp >= 33 && alerts.isEmpty) {
      alerts.add(const StudentAlert(
        emoji: '💧',
        headline: 'Hydration reminder for today',
        actions: [
          'Drink at least 3 liters of water',
          'Avoid caffeinated drinks in the heat',
          'Best outdoor time: 6–8 AM or after 5 PM',
        ],
      ));
    }

    return alerts;
  }

  // Best time for outdoor activity
  static String getBestOutdoorTime(WeatherData w) {
    final sunrise = DateTime.fromMillisecondsSinceEpoch(w.sunrise * 1000);
    final sunset = DateTime.fromMillisecondsSinceEpoch(w.sunset * 1000);
    final temp = w.temperature;

    if (temp >= 35) {
      return 'After ${sunset.hour}:${sunset.minute.toString().padLeft(2, '0')} PM';
    } else if (temp >= 28) {
      return '6:00 AM – 9:00 AM or after 5:00 PM';
    } else {
      return 'Anytime — weather is comfortable!';
    }
  }
}