import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class CircuitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.teal.withOpacity(0.04)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = AppTheme.teal.withOpacity(0.08)
      ..style = PaintingStyle.fill;

    final random = math.Random(42);

    // Draw circuit-like lines in bottom-right area
    final lines = [
      // Horizontal main lines
      [size.width * 0.6, size.height * 0.7, size.width * 0.95, size.height * 0.7],
      [size.width * 0.7, size.height * 0.75, size.width * 0.95, size.height * 0.75],
      [size.width * 0.65, size.height * 0.82, size.width * 0.95, size.height * 0.82],
      [size.width * 0.55, size.height * 0.88, size.width * 0.95, size.height * 0.88],
      // Vertical connectors
      [size.width * 0.7, size.height * 0.7, size.width * 0.7, size.height * 0.82],
      [size.width * 0.8, size.height * 0.7, size.width * 0.8, size.height * 0.88],
      [size.width * 0.9, size.height * 0.75, size.width * 0.9, size.height * 0.95],
      // Top-left corner traces
      [0, size.height * 0.1, size.width * 0.15, size.height * 0.1],
      [size.width * 0.05, size.height * 0.05, size.width * 0.05, size.height * 0.2],
      [size.width * 0.05, size.height * 0.15, size.width * 0.25, size.height * 0.15],
      [size.width * 0.15, size.height * 0.1, size.width * 0.15, size.height * 0.22],
    ];

    for (final l in lines) {
      canvas.drawLine(
        Offset(l[0].toDouble(), l[1].toDouble()),
        Offset(l[2].toDouble(), l[3].toDouble()),
        paint,
      );
    }

    // Draw junction dots
    final dots = [
      [size.width * 0.7, size.height * 0.7],
      [size.width * 0.8, size.height * 0.7],
      [size.width * 0.9, size.height * 0.75],
      [size.width * 0.7, size.height * 0.82],
      [size.width * 0.8, size.height * 0.88],
      [size.width * 0.05, size.height * 0.1],
      [size.width * 0.05, size.height * 0.15],
      [size.width * 0.15, size.height * 0.1],
      [size.width * 0.15, size.height * 0.15],
    ];

    for (final d in dots) {
      canvas.drawCircle(Offset(d[0].toDouble(), d[1].toDouble()), 2.5, dotPaint);
    }

    // Small chip rectangles
    final chipPaint = Paint()
      ..color = AppTheme.teal.withOpacity(0.06)
      ..style = PaintingStyle.fill;
    final chipBorderPaint = Paint()
      ..color = AppTheme.teal.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final chips = [
      Rect.fromLTWH(size.width * 0.72, size.height * 0.76, 16, 10),
      Rect.fromLTWH(size.width * 0.82, size.height * 0.78, 12, 8),
      Rect.fromLTWH(size.width * 0.60, size.height * 0.83, 10, 7),
      Rect.fromLTWH(size.width * 0.06, size.height * 0.11, 8, 6),
    ];

    for (final chip in chips) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(chip, const Radius.circular(2)),
        chipPaint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(chip, const Radius.circular(2)),
        chipBorderPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
