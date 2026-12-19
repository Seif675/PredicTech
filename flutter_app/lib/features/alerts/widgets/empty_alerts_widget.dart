import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class EmptyAlertsWidget extends StatelessWidget {
  const EmptyAlertsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.successGreen.withOpacity(0.08),
                border: Border.all(
                  color: AppTheme.successGreen.withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.verified_rounded,
                color: AppTheme.successGreen,
                size: 48,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'All Systems Normal',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'No alerts in this category.\nAll motors are operating within safe parameters.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 14,
                color: AppTheme.textMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            // System status indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStatusItem('Motor 1', true),
                const SizedBox(width: 16),
                _buildStatusItem('Motor 2', true),
                const SizedBox(width: 16),
                _buildStatusItem('Motor 3', true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusItem(String label, bool isOnline) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.cardBorder),
          ),
          child: Column(
            children: [
              Icon(
                Icons.electrical_services_rounded,
                color: isOnline
                    ? AppTheme.successGreen
                    : AppTheme.alertRed,
                size: 20,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                isOnline ? 'OK' : 'FAULT',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: isOnline
                      ? AppTheme.successGreen
                      : AppTheme.alertRed,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
