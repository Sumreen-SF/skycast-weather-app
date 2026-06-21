// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/weather_provider.dart';
import '../theme/weather_theme.dart';
import '../helpers/advice_helper.dart';
import '../widgets/weather_animation.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _searchCtrl = TextEditingController();
  late AnimationController _fadeCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeInOut);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<WeatherProvider>(builder: (ctx, prov, _) {
      final weather = prov.weather;
      final theme = weather != null
          ? WeatherTheme.fromCondition(weather.mainCondition, prov.isDarkMode)
          : (prov.isDarkMode ? WeatherTheme.nightTheme('') : WeatherTheme.sunny);

      return Scaffold(
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: theme.gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: prov.status == WeatherStatus.loading
                ? _buildLoading(theme)
                : prov.status == WeatherStatus.error
                ? _buildError(prov, theme)
                : _buildContent(prov, theme),
          ),
        ),
      );
    });
  }

  // ─── Loading ─────────────────────────────────────────
  Widget _buildLoading(WeatherTheme theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 50,
            height: 50,
            child: CircularProgressIndicator(
              color: theme.accentColor,
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 16),
          Text('Fetching weather...', style: TextStyle(color: theme.textColor, fontSize: 16)),
        ],
      ),
    );
  }

  // ─── Error ───────────────────────────────────────────
  Widget _buildError(WeatherProvider prov, WeatherTheme theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_rounded, size: 80, color: theme.textColor.withOpacity(0.6)),
            const SizedBox(height: 16),
            Text('Oops!', style: TextStyle(color: theme.textColor, fontSize: 28, fontFamily: 'Outfit', fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(prov.errorMessage, style: TextStyle(color: theme.subtextColor, fontSize: 14), textAlign: TextAlign.center),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => prov.fetchWeather(prov.lastCity),
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.accentColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Main Content ────────────────────────────────────
  Widget _buildContent(WeatherProvider prov, WeatherTheme theme) {
    final w = prov.weather!;

    return FadeTransition(
      opacity: _fadeAnim,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar
              _buildTopBar(prov, theme),
              const SizedBox(height: 8),

              // Search bar
              _buildSearchBar(prov, theme),
              const SizedBox(height: 24),

              // Hero section
              _buildHero(w, theme),
              const SizedBox(height: 24),

              // Stats row
              _buildStatsRow(w, theme),
              const SizedBox(height: 20),

              // Sunrise / Sunset
              _buildSunCard(w, theme),
              const SizedBox(height: 20),

              // Hourly forecast
              _buildHourlySection(w, theme),
              const SizedBox(height: 20),

              // 7-day forecast
              _buildDailySection(w, theme),
              const SizedBox(height: 20),

              // Air quality
              if (w.airQuality != null) _buildAQCard(w, theme),
              if (w.airQuality != null) const SizedBox(height: 20),

              // ⭐ Special Feature 1: Outfit Advisor
              _buildOutfitAdvisor(w, theme),
              const SizedBox(height: 20),

              // ⭐ Special Feature 2: Student Alerts
              _buildStudentAlerts(w, theme),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Top Bar ─────────────────────────────────────────
  Widget _buildTopBar(WeatherProvider prov, WeatherTheme theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('EEEE').format(DateTime.now()),
              style: TextStyle(color: theme.subtextColor, fontSize: 13, fontFamily: 'Outfit'),
            ),
            Text(
              DateFormat('d MMMM yyyy').format(DateTime.now()),
              style: TextStyle(color: theme.textColor, fontSize: 16, fontFamily: 'Outfit', fontWeight: FontWeight.w600),
            ),
          ],
        ),
        Row(
          children: [
            _IconBtn(
              icon: Icons.my_location_rounded,
              color: theme.textColor,
              onTap: () => prov.fetchCurrentLocation(),
            ),
            const SizedBox(width: 8),
            _IconBtn(
              icon: prov.isDarkMode ? Icons.wb_sunny_rounded : Icons.nightlight_round,
              color: theme.textColor,
              onTap: () => prov.toggleDarkMode(),
            ),
          ],
        ),
      ],
    );
  }

  // ─── Search Bar ──────────────────────────────────────
  Widget _buildSearchBar(WeatherProvider prov, WeatherTheme theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: TextField(
        controller: _searchCtrl,
        style: TextStyle(color: theme.textColor, fontFamily: 'Outfit'),
        decoration: InputDecoration(
          hintText: 'Search city...',
          hintStyle: TextStyle(color: theme.subtextColor),
          prefixIcon: Icon(Icons.search_rounded, color: theme.subtextColor),
          suffixIcon: IconButton(
            icon: Icon(Icons.arrow_forward_rounded, color: theme.accentColor),
            onPressed: () {
              if (_searchCtrl.text.trim().isNotEmpty) {
                prov.fetchWeather(_searchCtrl.text.trim());
                _searchCtrl.clear();
                FocusScope.of(context).unfocus();
              }
            },
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        onSubmitted: (val) {
          if (val.trim().isNotEmpty) {
            prov.fetchWeather(val.trim());
            _searchCtrl.clear();
          }
        },
      ),
    );
  }

  // ─── Hero Section ────────────────────────────────────
  Widget _buildHero(dynamic w, WeatherTheme theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.location_on_rounded, color: theme.accentColor, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    '${w.cityName}, ${w.country}',
                    style: TextStyle(color: theme.subtextColor, fontSize: 15, fontFamily: 'Outfit'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${w.temperature.round()}°C',
                style: TextStyle(
                  color: theme.textColor,
                  fontSize: 72,
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                w.description.toUpperCase(),
                style: TextStyle(color: theme.subtextColor, fontSize: 13, fontFamily: 'Outfit', letterSpacing: 1.5),
              ),
              const SizedBox(height: 6),
              Text(
                'H:${w.tempMax.round()}°  L:${w.tempMin.round()}°  Feels ${w.feelsLike.round()}°',
                style: TextStyle(color: theme.subtextColor, fontSize: 13, fontFamily: 'Outfit'),
              ),
            ],
          ),
        ),
        WeatherAnimation(theme: theme, size: 140),
      ],
    );
  }

  // ─── Stats Row ───────────────────────────────────────
  Widget _buildStatsRow(dynamic w, WeatherTheme theme) {
    return Row(
      children: [
        _StatChip(icon: Icons.water_drop_rounded, label: '${w.humidity}%', sub: 'Humidity', theme: theme),
        const SizedBox(width: 10),
        _StatChip(icon: Icons.air_rounded, label: '${w.windSpeed.toStringAsFixed(1)} m/s', sub: 'Wind', theme: theme),
        const SizedBox(width: 10),
        _StatChip(icon: Icons.compress_rounded, label: '${w.pressure} hPa', sub: 'Pressure', theme: theme),
      ],
    );
  }

  // ─── Sunrise / Sunset ────────────────────────────────
  Widget _buildSunCard(dynamic w, WeatherTheme theme) {
    final sunrise = DateFormat('h:mm a').format(DateTime.fromMillisecondsSinceEpoch(w.sunrise * 1000));
    final sunset = DateFormat('h:mm a').format(DateTime.fromMillisecondsSinceEpoch(w.sunset * 1000));

    return _Card(
      theme: theme,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _SunTime(icon: Icons.wb_twilight_rounded, label: 'Sunrise', time: sunrise, theme: theme),
          Container(width: 1, height: 40, color: theme.subtextColor.withOpacity(0.3)),
          _SunTime(icon: Icons.nights_stay_rounded, label: 'Sunset', time: sunset, theme: theme),
          Container(width: 1, height: 40, color: theme.subtextColor.withOpacity(0.3)),
          _SunTime(icon: Icons.visibility_rounded, label: 'Visibility', time: '${(w.visibility / 1000).toStringAsFixed(1)} km', theme: theme),
        ],
      ),
    );
  }

  // ─── Hourly Forecast ─────────────────────────────────
  Widget _buildHourlySection(dynamic w, WeatherTheme theme) {
    if (w.hourlyForecast.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'Hourly Forecast', theme: theme),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: w.hourlyForecast.length,
            itemBuilder: (ctx, i) {
              final h = w.hourlyForecast[i];
              return Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.2)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(
                      DateFormat('h a').format(h.time),
                      style: TextStyle(color: theme.subtextColor, fontSize: 12, fontFamily: 'Outfit'),
                    ),
                    Image.network(
                      'https://openweathermap.org/img/wn/${h.icon}.png',
                      width: 32,
                      height: 32,
                      errorBuilder: (_, __, ___) => Icon(Icons.cloud, color: theme.textColor, size: 24),
                    ),
                    Text(
                      '${h.temperature.round()}°',
                      style: TextStyle(color: theme.textColor, fontSize: 15, fontFamily: 'Outfit', fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ─── 7-day Forecast ──────────────────────────────────
  Widget _buildDailySection(dynamic w, WeatherTheme theme) {
    if (w.dailyForecast.isEmpty) return const SizedBox();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: '7-Day Forecast', theme: theme),
        const SizedBox(height: 12),
        _Card(
          theme: theme,
          child: Column(
            children: w.dailyForecast.asMap().entries.map<Widget>((entry) {
              final i = entry.key;
              final d = entry.value;
              return Column(
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 80,
                        child: Text(
                          i == 0 ? 'Today' : DateFormat('EEE').format(d.date),
                          style: TextStyle(color: theme.textColor, fontFamily: 'Outfit', fontWeight: FontWeight.w500),
                        ),
                      ),
                      Image.network(
                        'https://openweathermap.org/img/wn/${d.icon}.png',
                        width: 32,
                        height: 32,
                        errorBuilder: (_, __, ___) => Icon(Icons.cloud, color: theme.textColor, size: 24),
                      ),
                      const Spacer(),
                      if (d.pop > 0)
                        Row(children: [
                          Icon(Icons.water_drop_rounded, size: 14, color: Colors.blue[300]),
                          const SizedBox(width: 2),
                          Text('${(d.pop * 100).round()}%', style: TextStyle(color: Colors.blue[200], fontSize: 12)),
                          const SizedBox(width: 8),
                        ]),
                      Text('${d.tempMin.round()}°', style: TextStyle(color: theme.subtextColor, fontFamily: 'Outfit', fontSize: 14)),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 80,
                        child: _TempBar(min: d.tempMin, max: d.tempMax, overallMin: -5, overallMax: 45),
                      ),
                      const SizedBox(width: 8),
                      Text('${d.tempMax.round()}°', style: TextStyle(color: theme.textColor, fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  if (i < w.dailyForecast.length - 1)
                    Divider(color: Colors.white.withOpacity(0.1), height: 16),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ─── Air Quality ─────────────────────────────────────
  Widget _buildAQCard(dynamic w, WeatherTheme theme) {
    final aq = w.airQuality!;
    final colors = [Colors.green, Colors.yellow[700]!, Colors.orange, Colors.red, Colors.purple];
    final aqColor = colors[(aq.aqi - 1).clamp(0, 4)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'Air Quality', theme: theme),
        const SizedBox(height: 12),
        _Card(
          theme: theme,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: aqColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: aqColor.withOpacity(0.5)),
                    ),
                    child: Text(aq.aqiLabel, style: TextStyle(color: aqColor, fontFamily: 'Outfit', fontWeight: FontWeight.w600, fontSize: 15)),
                  ),
                  const SizedBox(width: 12),
                  Text('AQI ${aq.aqi}/5', style: TextStyle(color: theme.subtextColor, fontFamily: 'Outfit')),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _AQStat(label: 'PM2.5', value: '${aq.pm25.toStringAsFixed(1)}', theme: theme),
                  _AQStat(label: 'PM10', value: '${aq.pm10.toStringAsFixed(1)}', theme: theme),
                  _AQStat(label: 'NO₂', value: '${aq.no2.toStringAsFixed(1)}', theme: theme),
                  _AQStat(label: 'O₃', value: '${aq.o3.toStringAsFixed(1)}', theme: theme),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── ⭐ Outfit Advisor ───────────────────────────────
  Widget _buildOutfitAdvisor(dynamic w, WeatherTheme theme) {
    final advice = AdviceHelper.getOutfitAdvice(w);
    final urgencyColors = {
      'green': Colors.green[400]!,
      'yellow': Colors.amber[400]!,
      'red': Colors.red[400]!,
    };
    final urgColor = urgencyColors[advice.urgencyColor] ?? Colors.green;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'What Should I Wear?', theme: theme, emoji: '👗'),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: urgColor.withOpacity(0.4), width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(advice.emoji, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      advice.title,
                      style: TextStyle(color: theme.textColor, fontFamily: 'Outfit', fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...advice.tips.map((tip) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle_rounded, color: urgColor, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(tip, style: TextStyle(color: theme.subtextColor, fontFamily: 'Outfit', fontSize: 14))),
                  ],
                ),
              )),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.access_time_rounded, size: 14, color: theme.subtextColor),
                  const SizedBox(width: 4),
                  Text('Best outdoor time: ${AdviceHelper.getBestOutdoorTime(w)}',
                      style: TextStyle(color: theme.subtextColor, fontFamily: 'Outfit', fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ─── ⭐ Student Alerts ───────────────────────────────
  Widget _buildStudentAlerts(dynamic w, WeatherTheme theme) {
    final alerts = AdviceHelper.getStudentAlerts(w);
    if (alerts.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: 'Student Routine Alerts', theme: theme, emoji: '🎓'),
        const SizedBox(height: 12),
        ...alerts.map((alert) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: alert.isUrgent
                ? Colors.red.withOpacity(0.15)
                : Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: alert.isUrgent ? Colors.red.withOpacity(0.4) : Colors.white.withOpacity(0.2),
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(alert.emoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      alert.headline,
                      style: TextStyle(
                        color: theme.textColor,
                        fontFamily: 'Outfit',
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (alert.isUrgent)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text('URGENT', style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              ...alert.actions.map((a) => Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.arrow_right_rounded, color: theme.accentColor, size: 18),
                    Expanded(child: Text(a, style: TextStyle(color: theme.subtextColor, fontFamily: 'Outfit', fontSize: 13))),
                  ],
                ),
              )),
            ],
          ),
        )),
      ],
    );
  }
}

// ─── Helper Widgets ──────────────────────────────────────

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final WeatherTheme theme;
  const _StatChip({required this.icon, required this.label, required this.sub, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.accentColor, size: 18),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(color: theme.textColor, fontFamily: 'Outfit', fontSize: 14, fontWeight: FontWeight.w600)),
            Text(sub, style: TextStyle(color: theme.subtextColor, fontFamily: 'Outfit', fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _SunTime extends StatelessWidget {
  final IconData icon;
  final String label;
  final String time;
  final WeatherTheme theme;
  const _SunTime({required this.icon, required this.label, required this.time, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: theme.accentColor, size: 22),
        const SizedBox(height: 4),
        Text(time, style: TextStyle(color: theme.textColor, fontFamily: 'Outfit', fontWeight: FontWeight.w600, fontSize: 13)),
        Text(label, style: TextStyle(color: theme.subtextColor, fontFamily: 'Outfit', fontSize: 11)),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  final WeatherTheme theme;
  final Widget child;
  const _Card({required this.theme, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: child,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? emoji;
  final WeatherTheme theme;
  const _SectionTitle({required this.title, required this.theme, this.emoji});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (emoji != null) ...[
          Text(emoji!, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 6),
        ],
        Text(
          title,
          style: TextStyle(color: theme.textColor, fontFamily: 'Outfit', fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _TempBar extends StatelessWidget {
  final double min, max, overallMin, overallMax;
  const _TempBar({required this.min, required this.max, required this.overallMin, required this.overallMax});

  @override
  Widget build(BuildContext context) {
    final range = overallMax - overallMin;
    final start = (min - overallMin) / range;
    final end = (max - overallMin) / range;

    return LayoutBuilder(builder: (ctx, constraints) {
      return Stack(
        children: [
          Container(height: 4, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(2))),
          Positioned(
            left: constraints.maxWidth * start,
            width: constraints.maxWidth * (end - start),
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Colors.blue, Colors.orange]),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _AQStat extends StatelessWidget {
  final String label;
  final String value;
  final WeatherTheme theme;
  const _AQStat({required this.label, required this.value, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: theme.textColor, fontFamily: 'Outfit', fontWeight: FontWeight.w600, fontSize: 14)),
        Text(label, style: TextStyle(color: theme.subtextColor, fontFamily: 'Outfit', fontSize: 11)),
      ],
    );
  }
}