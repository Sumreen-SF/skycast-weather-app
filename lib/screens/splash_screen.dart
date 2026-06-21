// lib/screens/splash_screen.dart

import 'dart:math';
import 'package:flutter/material.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgCtrl;
  late AnimationController _logoCtrl;
  late AnimationController _textCtrl;
  late AnimationController _particleCtrl;
  late AnimationController _buttonCtrl;
  late AnimationController _orbitCtrl;

  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _textSlide;
  late Animation<double> _textOpacity;
  late Animation<double> _taglineOpacity;
  late Animation<double> _buttonSlide;
  late Animation<double> _buttonOpacity;

  @override
  void initState() {
    super.initState();

    _bgCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 8))
      ..repeat(reverse: true);

    _orbitCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 12))
      ..repeat();

    _particleCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))
      ..repeat();

    _logoCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _logoScale = CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut);
    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _logoCtrl, curve: const Interval(0, 0.4)),
    );

    _textCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _textSlide = Tween<double>(begin: 30, end: 0).animate(
      CurvedAnimation(parent: _textCtrl, curve: Curves.easeOutCubic),
    );
    _textOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut),
    );
    _taglineOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _textCtrl, curve: const Interval(0.4, 1.0)),
    );

    _buttonCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _buttonSlide = Tween<double>(begin: 40, end: 0).animate(
      CurvedAnimation(parent: _buttonCtrl, curve: Curves.easeOutCubic),
    );
    _buttonOpacity = Tween<double>(begin: 0, end: 1).animate(_buttonCtrl);

    _startSequence();
  }

  Future<void> _startSequence() async {
    await Future.delayed(const Duration(milliseconds: 300));
    await _logoCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 100));
    await _textCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    await _buttonCtrl.forward();
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _logoCtrl.dispose();
    _textCtrl.dispose();
    _particleCtrl.dispose();
    _buttonCtrl.dispose();
    _orbitCtrl.dispose();
    super.dispose();
  }

  void _enter() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const HomeScreen(),
        transitionDuration: const Duration(milliseconds: 700),
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: anim, curve: Curves.easeInOut),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgCtrl,
        builder: (_, __) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(const Color(0xFF0A0E27), const Color(0xFF1A0533), _bgCtrl.value)!,
                  Color.lerp(const Color(0xFF0D1F4A), const Color(0xFF0A2A4A), _bgCtrl.value)!,
                  Color.lerp(const Color(0xFF0F3460), const Color(0xFF16213E), _bgCtrl.value)!,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
            child: Stack(
              children: [
                // Floating orbs background
                _buildBackgroundOrbs(),
                // Orbit rings
                _buildOrbitRings(),
                // Floating particles
                _buildParticles(),
                // Main content
                _buildContent(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBackgroundOrbs() {
    return AnimatedBuilder(
      animation: _bgCtrl,
      builder: (_, __) {
        return Stack(
          children: [
            Positioned(
              top: -80 + 30 * _bgCtrl.value,
              right: -60 + 20 * _bgCtrl.value,
              child: _Orb(size: 280, color: const Color(0xFF4F46E5).withOpacity(0.18)),
            ),
            Positioned(
              bottom: -100 + 40 * _bgCtrl.value,
              left: -80,
              child: _Orb(size: 320, color: const Color(0xFF0EA5E9).withOpacity(0.12)),
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.4,
              right: -40,
              child: _Orb(size: 160, color: const Color(0xFFF59E0B).withOpacity(0.08)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOrbitRings() {
    return AnimatedBuilder(
      animation: _orbitCtrl,
      builder: (_, __) {
        final size = MediaQuery.of(context).size;
        return Positioned(
          top: size.height * 0.5 - 200,
          left: size.width * 0.5 - 200,
          child: Transform.rotate(
            angle: _orbitCtrl.value * 2 * pi,
            child: CustomPaint(
              size: const Size(400, 400),
              painter: _OrbitRingPainter(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildParticles() {
    return AnimatedBuilder(
      animation: _particleCtrl,
      builder: (_, __) {
        return CustomPaint(
          size: MediaQuery.of(context).size,
          painter: _ParticlePainter(_particleCtrl.value),
        );
      },
    );
  }

  Widget _buildContent() {
    final size = MediaQuery.of(context).size;
    return SafeArea(
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: Column(
          children: [
            const Spacer(flex: 2),

            // ── Animated Logo ──────────────────────────
            AnimatedBuilder(
              animation: _logoCtrl,
              builder: (_, __) {
                return Opacity(
                  opacity: _logoOpacity.value,
                  child: Transform.scale(
                    scale: 0.6 + 0.4 * _logoScale.value,
                    child: _buildLogo(),
                  ),
                );
              },
            ),

            const SizedBox(height: 36),

            // ── App Name ───────────────────────────────
            AnimatedBuilder(
              animation: _textCtrl,
              builder: (_, __) {
                return Opacity(
                  opacity: _textOpacity.value,
                  child: Transform.translate(
                    offset: Offset(0, _textSlide.value),
                    child: Column(
                      children: [
                        // App name with letter spacing
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [Color(0xFFFFFFFF), Color(0xFFBFD7FF)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ).createShader(bounds),
                          child: const Text(
                            'SkyCast',
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 58,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              letterSpacing: -1,
                              height: 1,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Animated divider
                        _AnimatedDivider(ctrl: _textCtrl),

                        const SizedBox(height: 14),

                        // Tagline
                        Opacity(
                          opacity: _taglineOpacity.value,
                          child: const Text(
                            'Weather that understands your day',
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 15,
                              color: Color(0xFF94B4D1),
                              fontWeight: FontWeight.w400,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const Spacer(flex: 2),

            // ── Feature Pills ──────────────────────────
            AnimatedBuilder(
              animation: _buttonCtrl,
              builder: (_, __) {
                return Opacity(
                  opacity: _buttonOpacity.value,
                  child: Transform.translate(
                    offset: Offset(0, _buttonSlide.value),
                    child: _buildFeaturePills(),
                  ),
                );
              },
            ),

            const SizedBox(height: 32),

            // ── CTA Button ─────────────────────────────
            AnimatedBuilder(
              animation: _buttonCtrl,
              builder: (_, __) {
                return Opacity(
                  opacity: _buttonOpacity.value,
                  child: Transform.translate(
                    offset: Offset(0, _buttonSlide.value),
                    child: _buildCTAButton(),
                  ),
                );
              },
            ),

            const SizedBox(height: 20),

            // ── Attribution ────────────────────────────
            AnimatedBuilder(
              animation: _buttonCtrl,
              builder: (_, __) {
                return Opacity(
                  opacity: _buttonOpacity.value * 0.5,
                  child: const Text(
                    'Powered by OpenWeatherMap',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 11,
                      color: Color(0xFF4A6B8A),
                      letterSpacing: 0.5,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return AnimatedBuilder(
      animation: _orbitCtrl,
      builder: (_, __) {
        return SizedBox(
          width: 140,
          height: 140,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer glow ring
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF4F8EF7).withOpacity(0.2),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              // Main icon bg
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E3A6E), Color(0xFF0D1F4A)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: const Color(0xFF4F8EF7).withOpacity(0.4),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4F8EF7).withOpacity(0.3),
                      blurRadius: 30,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: CustomPaint(
                  painter: _LogoIconPainter(_orbitCtrl.value),
                ),
              ),
              // Orbiting dot
              Transform.rotate(
                angle: _orbitCtrl.value * 2 * pi,
                child: Transform.translate(
                  offset: const Offset(0, -58),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFFBBF24),
                      boxShadow: [
                        BoxShadow(color: Color(0xFFFBBF24), blurRadius: 8, spreadRadius: 2),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFeaturePills() {
    final features = [
      ('☀️', 'Live Weather'),
      ('👗', 'Outfit AI'),
      ('🎓', 'Student Alerts'),
      ('🗓️', '7-Day Forecast'),
    ];

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: features.map((f) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.07),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.15)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(f.$1, style: const TextStyle(fontSize: 13)),
              const SizedBox(width: 5),
              Text(
                f.$2,
                style: const TextStyle(
                  fontFamily: 'Outfit',
                  fontSize: 12,
                  color: Color(0xFFBFD7FF),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCTAButton() {
    return GestureDetector(
      onTap: _enter,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 40),
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFF4F8EF7), Color(0xFF1D4ED8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4F8EF7).withOpacity(0.45),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Check My Weather',
              style: TextStyle(
                fontFamily: 'Outfit',
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 16),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Supporting Painters & Widgets ───────────────────────

class _Orb extends StatelessWidget {
  final double size;
  final Color color;
  const _Orb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

class _AnimatedDivider extends StatelessWidget {
  final AnimationController ctrl;
  const _AnimatedDivider({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) {
        return SizedBox(
          width: 200 * ctrl.value,
          height: 1.5,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.transparent, Color(0xFF4F8EF7), Colors.transparent],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OrbitRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = const Color(0xFF4F8EF7).withOpacity(0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(center, size.width * 0.48, paint);
    paint.color = const Color(0xFF4F8EF7).withOpacity(0.04);
    canvas.drawCircle(center, size.width * 0.38, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _ParticlePainter extends CustomPainter {
  final double progress;
  _ParticlePainter(this.progress);

  static const _positions = [
    [0.1, 0.15], [0.85, 0.22], [0.92, 0.68], [0.08, 0.72],
    [0.45, 0.05], [0.6, 0.9],  [0.25, 0.88], [0.78, 0.45],
    [0.15, 0.5], [0.95, 0.35],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < _positions.length; i++) {
      final phase = (progress + i * 0.1) % 1.0;
      final opacity = (sin(phase * 2 * pi) + 1) / 2 * 0.5;
      final paint = Paint()
        ..color = Colors.white.withOpacity(opacity * 0.6);
      final x = _positions[i][0] * size.width;
      final y = _positions[i][1] * size.height + sin(phase * 2 * pi + i) * 8;
      canvas.drawCircle(Offset(x, y), 1.5 + sin(phase * pi) * 0.8, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.progress != progress;
}

class _LogoIconPainter extends CustomPainter {
  final double rotation;
  _LogoIconPainter(this.rotation);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Sun
    final sunPaint = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0xFFFBBF24), const Color(0xFFF59E0B)],
      ).createShader(Rect.fromCircle(center: Offset(cx - 8, cy - 10), radius: 18));
    canvas.drawCircle(Offset(cx - 8, cy - 10), 18, sunPaint);

    // Cloud body (white)
    final cloudPaint = Paint()..color = Colors.white.withOpacity(0.95);
    final roundRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx + 4, cy + 8), width: 52, height: 22),
      const Radius.circular(12),
    );
    canvas.drawRRect(roundRect, cloudPaint);
    canvas.drawCircle(Offset(cx - 4, cy + 4), 13, cloudPaint);
    canvas.drawCircle(Offset(cx + 10, cy + 2), 16, cloudPaint);
    canvas.drawCircle(Offset(cx + 22, cy + 8), 11, cloudPaint);

    // Rain drops
    final rainPaint = Paint()
      ..color = const Color(0xFF93C5FD)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final drops = [
      [cx - 8, cy + 22.0],
      [cx + 4, cy + 26.0],
      [cx + 16, cy + 22.0],
    ];
    for (final d in drops) {
      canvas.drawLine(Offset(d[0], d[1]), Offset(d[0] - 2, d[1] + 8), rainPaint);
    }
  }

  @override
  bool shouldRepaint(_LogoIconPainter old) => old.rotation != rotation;
}