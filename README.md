# SkyCast — Mood-Based Weather App

A Flutter mobile app that delivers live weather alongside personalized outfit advice and student commute alerts, with a UI that dynamically re-themes itself to match the sky outside.

## Features

* 🌦️ Live weather — current conditions, 24-hour and 7-day forecasts, humidity, wind, pressure, sunrise/sunset, and air quality index
* 👗 AI-style outfit advisor that recommends what to wear based on temperature, condition, and time of day
* 🎓 Student routine alerts — commute warnings, best outdoor study windows, and next-day heads-ups
* 🎨 Mood-based UI — gradient, color palette, and hand-painted animation (sun, rain, storm, snow, night) shift automatically with the weather
* 📍 Current-location weather via GPS, plus city search
* 🌗 Dark / light mode toggle

## Tech Stack

* **Framework:** Flutter
* **Language:** Dart
* **State Management:** Provider
* **Weather Data:** OpenWeatherMap API (Current, Forecast, Air Pollution)
* **Location:** Geolocator
* **Storage:** SharedPreferences (local, on-device)
* **IDE:** Android Studio

## Why I built this

I wanted to move past a generic "temperature and icon" weather app and build something that actually changes how someone plans their day — what to wear, when to leave, when it's safe to be outside. It's also where I practiced custom animation work in Flutter (everything you see is hand-painted with `CustomPainter`, no GIF or Lottie assets) and rule-based logic design for the advisory features.

## Status

Actively developed as a personal/lab project.

## Acknowledgements

* Weather data from [OpenWeatherMap](https://openweathermap.org/)
* Font: [Outfit](https://fonts.google.com/specimen/Outfit) by Rodrigo Fuenzalida
* Icons: Material Icons
