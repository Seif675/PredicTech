import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class IndustrialLogo extends StatefulWidget {
  final double size;
  const IndustrialLogo({super.key, this.size = 80});

  @override
  State<IndustrialLogo> createState() => _IndustrialLogoState();
}

class _IndustrialLogoState extends State<IndustrialLogo>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotateController;

  @override
  void initState() {
    super.initState();
    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer glow
          Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppTheme.teal.withOpacity(0.18),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          // Outer rotating gear
          AnimatedBuilder(
            animation: _rotateController,
            builder: (_, __) => Transform.rotate(
              angle: _rotateController.value * 2 * math.pi,
              child: CustomPaint(
                size: Size(widget.size, widget.size),
                painter: GearPainter(
                  teethCount: 12,
                  innerRadiusFactor: 0.68,
                  toothHeightFactor: 0.14,
                  holeRadiusFactor: 0.28,
                  fillColor: AppTheme.navyLight,
                  borderColor: AppTheme.teal.withOpacity(0.55),
                ),
              ),
            ),
          ),
          // Inner gear (reverse)
          AnimatedBuilder(
            animation: _rotateController,
            builder: (_, __) => Transform.rotate(
              angle: -_rotateController.value * 2 * math.pi,
              child: CustomPaint(
                size: Size(widget.size * 0.52, widget.size * 0.52),
                painter: GearPainter(
                  teethCount: 7,
                  innerRadiusFactor: 0.70,
                  toothHeightFactor: 0.16,
                  holeRadiusFactor: 0.30,
                  fillColor: AppTheme.navyMid,
                  borderColor: AppTheme.tealLight.withOpacity(0.7),
                ),
              ),
            ),
          ),
          // Lightning bolt icon in center
          Icon(
            Icons.bolt_rounded,
            size: widget.size * 0.28,
            color: AppTheme.teal,
          ),
        ],
      ),
    );
  }
}

class GearPainter extends CustomPainter {
  final int teethCount;
  final double innerRadiusFactor;
  final double toothHeightFactor;
  final double holeRadiusFactor;
  final Color fillColor;
  final Color borderColor;

  GearPainter({
    this.teethCount = 10,
    this.innerRadiusFactor = 0.72,
    this.toothHeightFactor = 0.18,
    this.holeRadiusFactor = 0.28,
    required this.fillColor,
    required this.borderColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final R = size.width / 2;
    final innerRadius = R * innerRadiusFactor;
    final toothHeight = R * toothHeightFactor;
    final holeRadius = R * holeRadiusFactor;
    final angleStep = 2 * math.pi / teethCount;
    final toothSpan = angleStep * 0.35;

    final fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round;

    final path = Path();

    for (int i = 0; i < teethCount; i++) {
      final baseAngle = i * angleStep - math.pi / 2;

      final a1 = baseAngle - toothSpan / 2;
      final a2 = baseAngle - toothSpan / 3;
      final a3 = baseAngle + toothSpan / 3;
      final a4 = baseAngle + toothSpan / 2;

      final p1 = center + Offset(math.cos(a1) * innerRadius, math.sin(a1) * innerRadius);
      final p2 = center + Offset(math.cos(a2) * (innerRadius + toothHeight), math.sin(a2) * (innerRadius + toothHeight));
      final p3 = center + Offset(math.cos(a3) * (innerRadius + toothHeight), math.sin(a3) * (innerRadius + toothHeight));
      final p4 = center + Offset(math.cos(a4) * innerRadius, math.sin(a4) * innerRadius);

      if (i == 0) {
        path.moveTo(p1.dx, p1.dy);
      } else {
        path.lineTo(p1.dx, p1.dy);
      }
      path.lineTo(p2.dx, p2.dy);
      path.lineTo(p3.dx, p3.dy);
      path.lineTo(p4.dx, p4.dy);

      // Arc connecting to next tooth
      final startAngle = a4;
      final sweepAngle = angleStep - toothSpan;
      path.arcTo(
        Rect.fromCircle(center: center, radius: innerRadius),
        startAngle,
        sweepAngle,
        false,
      );
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);

    // Hole
    canvas.drawCircle(center, holeRadius, Paint()..color = AppTheme.navyDark);
    canvas.drawCircle(center, holeRadius, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
