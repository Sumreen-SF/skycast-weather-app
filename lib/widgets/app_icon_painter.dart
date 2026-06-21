// lib/widgets/app_icon_painter.dart
// This painter is used to generate the app icon concept.
// For the actual launcher icon, see the README instructions below.

import 'dart:math';
import 'package:flutter/material.dart';

class AppIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    // Background gradient
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0D1F4A), Color(0xFF0A0E27)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(size.width * 0.22));
    canvas.drawRRect(rr, bgPaint);

    // Subtle inner glow ring
    final glowPaint = Paint()
      ..color = const Color(0xFF4F8EF7).withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.04;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.deflate(size.width * 0.06),
        Radius.circular(size.width * 0.18),
      ),
      glowPaint,
    );

    // ── Sun ──────────────────────────────────────────
    final sunCx = cx - size.width * 0.12;
    final sunCy = cy - size.height * 0.10;
    final sunR = size.width * 0.18;

    // Sun glow
    final sunGlowPaint = Paint()
      ..color = const Color(0xFFFBBF24).withOpacity(0.25)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, sunR * 0.7);
    canvas.drawCircle(Offset(sunCx, sunCy), sunR * 1.4, sunGlowPaint);

    // Sun core
    final sunPaint = Paint()
      ..shader = RadialGradient(
        colors: [const Color(0xFFFDE68A), const Color(0xFFF59E0B)],
      ).createShader(Rect.fromCircle(center: Offset(sunCx, sunCy), radius: sunR));
    canvas.drawCircle(Offset(sunCx, sunCy), sunR, sunPaint);

    // Sun rays
    final rayPaint = Paint()
      ..color = const Color(0xFFFBBF24).withOpacity(0.6)
      ..strokeWidth = size.width * 0.025
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 8; i++) {
      final angle = (i / 8) * 2 * pi - pi / 8;
      final inner = sunR * 1.3;
      final outer = sunR * 1.65;
      canvas.drawLine(
        Offset(sunCx + cos(angle) * inner, sunCy + sin(angle) * inner),
        Offset(sunCx + cos(angle) * outer, sunCy + sin(angle) * outer),
        rayPaint,
      );
    }

    // ── Cloud ─────────────────────────────────────────
    final cloudCx = cx + size.width * 0.06;
    final cloudCy = cy + size.height * 0.08;

    // Cloud shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.2)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.04);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cloudCx, cloudCy + size.height * 0.03),
          width: size.width * 0.55,
          height: size.height * 0.22,
        ),
        Radius.circular(size.width * 0.12),
      ),
      shadowPaint,
    );

    final cloudPaint = Paint()..color = Colors.white.withOpacity(0.96);

    // Cloud body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cloudCx, cloudCy),
          width: size.width * 0.55,
          height: size.height * 0.22,
        ),
        Radius.circular(size.width * 0.12),
      ),
      cloudPaint,
    );

    // Cloud bumps
    canvas.drawCircle(Offset(cloudCx - size.width * 0.1, cloudCy - size.height * 0.05), size.width * 0.13, cloudPaint);
    canvas.drawCircle(Offset(cloudCx + size.width * 0.05, cloudCy - size.height * 0.09), size.width * 0.17, cloudPaint);
    canvas.drawCircle(Offset(cloudCx + size.width * 0.19, cloudCy - size.height * 0.03), size.width * 0.11, cloudPaint);

    // ── Rain drops ───────────────────────────────────
    final rainPaint = Paint()
      ..color = const Color(0xFF93C5FD).withOpacity(0.9)
      ..strokeWidth = size.width * 0.025
      ..strokeCap = StrokeCap.round;

    final dropXs = [cloudCx - size.width * 0.15, cloudCx + size.width * 0.0, cloudCx + size.width * 0.15];
    for (final dx in dropXs) {
      final startY = cloudCy + size.height * 0.14;
      canvas.drawLine(
        Offset(dx, startY),
        Offset(dx - size.width * 0.02, startY + size.height * 0.1),
        rainPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_) => false;
}


/// A preview widget you can use in the app to see the icon
class AppIconPreview extends StatelessWidget {
  final double size;
  const AppIconPreview({super.key, this.size = 100});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: AppIconPainter()),
    );
  }
}