import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final bool isAnomaly;

  const StatusBadge({super.key, required this.isAnomaly});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isAnomaly
            ? AppTheme.alertRed.withOpacity(0.15)
            : AppTheme.successGreen.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isAnomaly
              ? AppTheme.alertRed.withOpacity(0.4)
              : AppTheme.successGreen.withOpacity(0.35),
          width: 1.2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isAnomaly ? Icons.warning_rounded : Icons.check_circle_rounded,
            color: isAnomaly ? AppTheme.alertRed : AppTheme.successGreen,
            size: 14,
          ),
          const SizedBox(width: 6),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              isAnomaly ? 'Anomaly' : 'Normal',
              key: ValueKey(isAnomaly),
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color:
                    isAnomaly ? AppTheme.alertRed : AppTheme.successGreen,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
