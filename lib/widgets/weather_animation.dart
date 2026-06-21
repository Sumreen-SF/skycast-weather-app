// lib/widgets/weather_animation.dart

import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/weather_theme.dart';

class WeatherAnimation extends StatefulWidget {
  final WeatherTheme theme;
  final double size;

  const WeatherAnimation({super.key, required this.theme, this.size = 160});

  @override
  State<WeatherAnimation> createState() => _WeatherAnimationState();
}

class _WeatherAnimationState extends State<WeatherAnimation>
    with TickerProviderStateMixin {
  late AnimationController _rotateCtrl;
  late AnimationController _pulseCtrl;
  late AnimationController _rainCtrl;
  late AnimationController _lightningCtrl;
  late AnimationController _snowCtrl;

  @override
  void initState() {
    super.initState();
    _rotateCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _rainCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    _lightningCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..repeat(reverse: true);
    _snowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _rotateCtrl.dispose();
    _pulseCtrl.dispose();
    _rainCtrl.dispose();
    _lightningCtrl.dispose();
    _snowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: _buildAnimation(),
    );
  }

  Widget _buildAnimation() {
    switch (widget.theme.condition) {
      case 'sunny':
        return _SunAnimation(
          size: widget.size,
          rotateCtrl: _rotateCtrl,
          pulseCtrl: _pulseCtrl,
        );
      case 'rainy':
        return _RainAnimation(size: widget.size, ctrl: _rainCtrl);
      case 'stormy':
        return _StormAnimation(
          size: widget.size,
          rainCtrl: _rainCtrl,
          lightningCtrl: _lightningCtrl,
        );
      case 'snowy':
        return _SnowAnimation(size: widget.size, ctrl: _snowCtrl);
      case 'night':
        return _NightAnimation(size: widget.size, pulseCtrl: _pulseCtrl);
      case 'cloudy':
      case 'foggy':
      default:
        return _CloudAnimation(size: widget.size, pulseCtrl: _pulseCtrl);
    }
  }
}

// ─── Sun Animation ───────────────────────────────────────
class _SunAnimation extends StatelessWidget {
  final double size;
  final AnimationController rotateCtrl;
  final AnimationController pulseCtrl;

  const _SunAnimation({required this.size, required this.rotateCtrl, required this.pulseCtrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([rotateCtrl, pulseCtrl]),
      builder: (_, __) {
        final pulse = 0.95 + 0.05 * pulseCtrl.value;
        return Transform.scale(
          scale: pulse,
          child: CustomPaint(
            size: Size(size, size),
            painter: _SunPainter(rotateCtrl.value),
          ),
        );
      },
    );
  }
}

class _SunPainter extends CustomPainter {
  final double rotation;
  _SunPainter(this.rotation);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.28;

    // Glow
    final glowPaint = Paint()
      ..color = Colors.orange.withOpacity(0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(center, r * 1.5, glowPaint);

    // Core
    final sunPaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.yellow[300]!, Colors.orange[400]!],
      ).createShader(Rect.fromCircle(center: center, radius: r));
    canvas.drawCircle(center, r, sunPaint);

    // Rays
    final rayPaint = Paint()
      ..color = Colors.orange[300]!.withOpacity(0.8)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation * 2 * pi);
    for (int i = 0; i < 12; i++) {
      final angle = (i / 12) * 2 * pi;
      final innerR = r * 1.25;
      final outerR = r * 1.6;
      canvas.drawLine(
        Offset(cos(angle) * innerR, sin(angle) * innerR),
        Offset(cos(angle) * outerR, sin(angle) * outerR),
        rayPaint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SunPainter old) => old.rotation != rotation;
}

// ─── Cloud Animation ─────────────────────────────────────
class _CloudAnimation extends StatelessWidget {
  final double size;
  final AnimationController pulseCtrl;

  const _CloudAnimation({required this.size, required this.pulseCtrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulseCtrl,
      builder: (_, __) {
        final offset = 4 * sin(pulseCtrl.value * pi);
        return Transform.translate(
          offset: Offset(offset, 0),
          child: CustomPaint(
            size: Size(size, size),
            painter: _CloudPainter(),
          ),
        );
      },
    );
  }
}

class _CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.1)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    final cx = size.width / 2;
    final cy = size.height / 2 + 10;

    // Shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + 5), width: size.width * 0.7, height: size.height * 0.35),
        const Radius.circular(40),
      ),
      shadowPaint,
    );

    // Main cloud body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: size.width * 0.7, height: size.height * 0.35),
        const Radius.circular(40),
      ),
      paint,
    );

    // Cloud bumps
    canvas.drawCircle(Offset(cx - size.width * 0.12, cy - size.height * 0.06), size.width * 0.16, paint);
    canvas.drawCircle(Offset(cx + size.width * 0.08, cy - size.height * 0.1), size.width * 0.2, paint);
    canvas.drawCircle(Offset(cx + size.width * 0.22, cy - size.height * 0.02), size.width * 0.13, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Rain Animation ──────────────────────────────────────
class _RainAnimation extends StatelessWidget {
  final double size;
  final AnimationController ctrl;

  const _RainAnimation({required this.size, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) {
        return CustomPaint(
          size: Size(size, size),
          painter: _RainPainter(ctrl.value),
        );
      },
    );
  }
}

class _RainPainter extends CustomPainter {
  final double progress;
  final _rng = Random(42);
  _RainPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    // Cloud
    final cloudPaint = Paint()..color = Colors.grey[400]!.withOpacity(0.9);
    final cx = size.width / 2;
    final cy = size.height * 0.3;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: size.width * 0.7, height: size.height * 0.25),
        const Radius.circular(30),
      ),
      cloudPaint,
    );
    canvas.drawCircle(Offset(cx - size.width * 0.1, cy - 8), size.width * 0.14, cloudPaint);
    canvas.drawCircle(Offset(cx + size.width * 0.06, cy - 12), size.width * 0.18, cloudPaint);

    // Rain drops
    final rainPaint = Paint()
      ..color = Colors.lightBlue[300]!.withOpacity(0.8)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 12; i++) {
      final x = size.width * 0.15 + (size.width * 0.7) * (i / 12);
      final offset = (progress + i * 0.08) % 1.0;
      final startY = size.height * 0.45 + offset * size.height * 0.5;
      final endY = startY + size.height * 0.1;
      if (startY < size.height) {
        canvas.drawLine(Offset(x, startY), Offset(x - 2, endY), rainPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_RainPainter old) => old.progress != progress;
}

// ─── Storm Animation ─────────────────────────────────────
class _StormAnimation extends StatelessWidget {
  final double size;
  final AnimationController rainCtrl;
  final AnimationController lightningCtrl;

  const _StormAnimation({required this.size, required this.rainCtrl, required this.lightningCtrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([rainCtrl, lightningCtrl]),
      builder: (_, __) {
        return CustomPaint(
          size: Size(size, size),
          painter: _StormPainter(rainCtrl.value, lightningCtrl.value),
        );
      },
    );
  }
}

class _StormPainter extends CustomPainter {
  final double rain;
  final double lightning;
  _StormPainter(this.rain, this.lightning);

  @override
  void paint(Canvas canvas, Size size) {
    // Dark cloud
    final cloudPaint = Paint()..color = Colors.grey[800]!;
    final cx = size.width / 2;
    final cy = size.height * 0.28;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: size.width * 0.75, height: size.height * 0.28),
        const Radius.circular(30),
      ),
      cloudPaint,
    );
    canvas.drawCircle(Offset(cx - size.width * 0.15, cy - 8), size.width * 0.16, cloudPaint);
    canvas.drawCircle(Offset(cx + size.width * 0.08, cy - 14), size.width * 0.2, cloudPaint);

    // Lightning bolt
    if (lightning > 0.3) {
      final lPaint = Paint()
        ..color = Colors.yellow[300]!.withOpacity(lightning)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final path = Path();
      path.moveTo(cx + 5, size.height * 0.45);
      path.lineTo(cx - 10, size.height * 0.62);
      path.lineTo(cx + 5, size.height * 0.62);
      path.lineTo(cx - 8, size.height * 0.82);
      canvas.drawPath(path, lPaint);

      // Glow
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.yellow[200]!.withOpacity(lightning * 0.4)
          ..strokeWidth = 8
          ..style = PaintingStyle.stroke
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }

    // Heavy rain
    final rainPaint = Paint()
      ..color = Colors.blue[200]!.withOpacity(0.7)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 16; i++) {
      final x = size.width * 0.1 + (size.width * 0.8) * (i / 16);
      final offset = (rain + i * 0.06) % 1.0;
      final startY = size.height * 0.5 + offset * size.height * 0.45;
      if (startY < size.height) {
        canvas.drawLine(Offset(x, startY), Offset(x - 3, startY + size.height * 0.08), rainPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_StormPainter old) => old.rain != rain || old.lightning != lightning;
}

// ─── Snow Animation ──────────────────────────────────────
class _SnowAnimation extends StatelessWidget {
  final double size;
  final AnimationController ctrl;
  const _SnowAnimation({required this.size, required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ctrl,
      builder: (_, __) => CustomPaint(
        size: Size(size, size),
        painter: _SnowPainter(ctrl.value),
      ),
    );
  }
}

class _SnowPainter extends CustomPainter {
  final double progress;
  _SnowPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final cloudPaint = Paint()..color = Colors.white.withOpacity(0.9);
    final cx = size.width / 2;
    final cy = size.height * 0.3;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: size.width * 0.7, height: size.height * 0.25),
        const Radius.circular(30),
      ),
      cloudPaint,
    );
    canvas.drawCircle(Offset(cx - size.width * 0.1, cy - 8), size.width * 0.14, cloudPaint);
    canvas.drawCircle(Offset(cx + size.width * 0.08, cy - 12), size.width * 0.18, cloudPaint);

    final snowPaint = Paint()..color = Colors.white.withOpacity(0.9);
    final positions = [0.2, 0.4, 0.6, 0.8, 0.3, 0.55, 0.7];
    for (int i = 0; i < positions.length; i++) {
      final x = size.width * positions[i];
      final offset = (progress + i * 0.14) % 1.0;
      final y = size.height * 0.45 + offset * size.height * 0.5;
      final drift = sin(progress * 2 * pi + i) * 5;
      if (y < size.height) {
        canvas.drawCircle(Offset(x + drift, y), 3, snowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_SnowPainter old) => old.progress != progress;
}

// ─── Night Animation ─────────────────────────────────────
class _NightAnimation extends StatelessWidget {
  final double size;
  final AnimationController pulseCtrl;
  const _NightAnimation({required this.size, required this.pulseCtrl});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pulseCtrl,
      builder: (_, __) => CustomPaint(
        size: Size(size, size),
        painter: _NightPainter(pulseCtrl.value),
      ),
    );
  }
}

class _NightPainter extends CustomPainter {
  final double pulse;
  _NightPainter(this.pulse);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Moon glow
    final glowPaint = Paint()
      ..color = Colors.blue[100]!.withOpacity(0.15 + 0.05 * pulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 25);
    canvas.drawCircle(Offset(cx - 5, cy - 5), size.width * 0.35, glowPaint);

    // Moon
    final moonPaint = Paint()..color = Colors.yellow[100]!.withOpacity(0.95);
    canvas.drawCircle(Offset(cx, cy), size.width * 0.28, moonPaint);

    // Shadow to create crescent
    final shadowPaint = Paint()..color = const Color(0xFF0D1117);
    canvas.drawCircle(Offset(cx + size.width * 0.1, cy - size.height * 0.05), size.width * 0.22, shadowPaint);

    // Stars
    final starPaint = Paint()..color = Colors.white.withOpacity(0.8 + 0.2 * pulse);
    final stars = [
      Offset(size.width * 0.8, size.height * 0.15),
      Offset(size.width * 0.15, size.height * 0.2),
      Offset(size.width * 0.85, size.height * 0.55),
      Offset(size.width * 0.1, size.height * 0.6),
      Offset(size.width * 0.75, size.height * 0.75),
    ];
    for (final s in stars) {
      canvas.drawCircle(s, 2.5, starPaint);
    }
  }

  @override
  bool shouldRepaint(_NightPainter old) => old.pulse != pulse;
}