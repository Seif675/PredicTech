import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class GaugePainter extends CustomPainter {
  final double value; // 0.0 to 1.0
  final bool isAnomaly;
  final double safeZoneFraction;

  GaugePainter({
    required this.value,
    required this.isAnomaly,
    this.safeZoneFraction = 0.42,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 12;
    const startAngle = math.pi * 0.75;
    const sweepAngle = math.pi * 1.5;

    // === Track background ===
    final trackPaint = Paint()
      ..color = AppTheme.navyLight.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    // === Safe zone (teal section) ===
    final safeAngle = sweepAngle * safeZoneFraction;
    final safePaint = Paint()
      ..color = AppTheme.teal.withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.butt;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      safeAngle,
      false,
      safePaint,
    );

    // === Warning zone (orange section) ===
    final warnPaint = Paint()
      ..color = AppTheme.warningOrange.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.butt;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle + safeAngle,
      sweepAngle * 0.25,
      false,
      warnPaint,
    );

    // === Critical zone (red section) ===
    final critPaint = Paint()
      ..color = AppTheme.alertRed.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.butt;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle + safeAngle + sweepAngle * 0.25,
      sweepAngle * (1 - safeZoneFraction - 0.25),
      false,
      critPaint,
    );

    // === Active value arc ===
    final valueAngle = sweepAngle * value;
    Color arcColor;
    if (value <= safeZoneFraction) {
      arcColor = AppTheme.teal;
    } else if (value <= safeZoneFraction + 0.25) {
      arcColor = AppTheme.warningOrange;
    } else {
      arcColor = AppTheme.alertRed;
    }

    // Gradient shader for the active arc
    final gradient = SweepGradient(
      startAngle: startAngle,
      endAngle: startAngle + sweepAngle,
      colors: [
        AppTheme.teal,
        AppTheme.teal,
        AppTheme.warningOrange,
        AppTheme.alertRed,
      ],
      stops: const [0.0, 0.42, 0.67, 1.0],
    );

    final shaderRect = Rect.fromCircle(center: center, radius: radius);
    final activePaint = Paint()
      ..shader = gradient.createShader(shaderRect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    if (value > 0) {
      canvas.drawArc(
        shaderRect,
        startAngle,
        valueAngle,
        false,
        activePaint,
      );
    }

    // === Needle ===
    final needleAngle = startAngle + valueAngle;
    final needleLength = radius - 18;
    final needleX = center.dx + math.cos(needleAngle) * needleLength;
    final needleY = center.dy + math.sin(needleAngle) * needleLength;

    final needlePaint = Paint()
      ..color = arcColor
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, Offset(needleX, needleY), needlePaint);

    // Center dot
    canvas.drawCircle(
      center,
      6,
      Paint()..color = arcColor,
    );
    canvas.drawCircle(
      center,
      4,
      Paint()..color = AppTheme.cardBackground,
    );

    // === Tick marks ===
    _drawTicks(canvas, center, radius, startAngle, sweepAngle);
  }

  void _drawTicks(Canvas canvas, Offset center, double radius,
      double startAngle, double sweepAngle) {
    final tickPaint = Paint()
      ..color = AppTheme.textMuted.withOpacity(0.4)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i <= 12; i++) {
      final angle = startAngle + (sweepAngle * i / 12);
      final isMajor = i % 3 == 0;
      final outerR = radius - 16;
      final innerR = outerR - (isMajor ? 10 : 5);

      final outer = Offset(
        center.dx + math.cos(angle) * outerR,
        center.dy + math.sin(angle) * outerR,
      );
      final inner = Offset(
        center.dx + math.cos(angle) * innerR,
        center.dy + math.sin(angle) * innerR,
      );

      tickPaint.strokeWidth = isMajor ? 1.5 : 1;
      tickPaint.color = isMajor
          ? AppTheme.textMuted.withOpacity(0.5)
          : AppTheme.textMuted.withOpacity(0.25);
      canvas.drawLine(outer, inner, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant GaugePainter oldDelegate) =>
      oldDelegate.value != value || oldDelegate.isAnomaly != isAnomaly;
}
