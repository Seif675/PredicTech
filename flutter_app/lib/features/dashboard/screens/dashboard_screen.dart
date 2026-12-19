import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/sensor_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/models/sensor_status.dart';
import '../widgets/gauge_painter.dart';
import '../widgets/stat_card.dart';
import '../widgets/status_badge.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _valueController;
  late Animation<double> _pulseAnimation;
  double _previousValue = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _valueController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SensorProvider>(
      builder: (ctx, sensor, _) {
        final isAnomaly = sensor.status.isAnomaly;
        return Scaffold(
          backgroundColor: AppTheme.navyDark,
          body: SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // App Bar
                SliverToBoxAdapter(
                  child: _buildHeader(sensor, isAnomaly),
                ),
                // Content
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: 16),
                      // Gauge card
                      _buildGaugeCard(sensor, isAnomaly),
                      const SizedBox(height: 16),
                      // Chart card
                      _buildChartCard(sensor),
                      const SizedBox(height: 16),
                      // Stats row
                      _buildStatsRow(sensor),
                      const SizedBox(height: 8),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(SensorProvider sensor, bool isAnomaly) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      decoration: BoxDecoration(
        color: AppTheme.navyDark,
        border: Border(
          bottom: BorderSide(
            color: AppTheme.cardBorder,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Left: Title
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Predictive Maintenance',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isAnomaly
                            ? AppTheme.alertRed
                            : AppTheme.successGreen,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Motor Sensor — Live',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Right: Status badge
          StatusBadge(isAnomaly: isAnomaly),
        ],
      ),
    );
  }

  Widget _buildGaugeCard(SensorProvider sensor, bool isAnomaly) {
    final value = sensor.currentValue;
    final maxValue = 12.0;
    final safeMax = 5.0;
    final normalizedValue = (value.abs().clamp(0.0, maxValue)) / maxValue;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isAnomaly
              ? AppTheme.alertRed.withOpacity(0.4)
              : AppTheme.cardBorder,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: isAnomaly
                ? AppTheme.alertRed.withOpacity(0.08)
                : AppTheme.teal.withOpacity(0.06),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.speed_rounded,
                color: AppTheme.teal,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Text(
                'Current Reading',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              const Spacer(),
              AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (_, __) => Opacity(
                  opacity: _pulseAnimation.value,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.teal.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.teal,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          'LIVE',
                          style: TextStyle(
                            color: AppTheme.teal,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Gauge
          SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Background glow
                if (isAnomaly)
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (_, __) => Container(
                      width: 200 * _pulseAnimation.value,
                      height: 200 * _pulseAnimation.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppTheme.alertRed.withOpacity(0.08),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                // Gauge painter
                CustomPaint(
                  size: const Size(200, 200),
                  painter: GaugePainter(
                    value: normalizedValue,
                    isAnomaly: isAnomaly,
                    safeZoneFraction: safeMax / maxValue,
                  ),
                ),
                // Center value
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: _previousValue, end: value),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOutCubic,
                      builder: (_, val, __) {
                        return Text(
                          '${val.toStringAsFixed(2)} A',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: isAnomaly
                                ? AppTheme.alertRed
                                : AppTheme.textPrimary,
                            letterSpacing: -1,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Current Value',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Safe zone indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildRangeChip('Safe Zone', '-5A to +5A', AppTheme.teal),
              const SizedBox(width: 12),
              _buildRangeChip(
                'Threshold',
                '±5A',
                isAnomaly ? AppTheme.alertRed : AppTheme.textMuted,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRangeChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              color: color.withOpacity(0.7),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(SensorProvider sensor) {
    final readings = sensor.readings;
    if (readings.isEmpty) return const SizedBox.shrink();

    final spots = readings
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.value))
        .toList();

    final startTime = readings.first.timestamp;
    final endTime = readings.last.timestamp;
    final isAnomaly = sensor.status.isAnomaly;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.show_chart_rounded,
                color: AppTheme.teal,
                size: 18,
              ),
              const SizedBox(width: 8),
              const Text(
                'Current History',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                'Last 60 readings',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 5,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppTheme.cardBorder,
                    strokeWidth: 1,
                    dashArray: [4, 4],
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: 5,
                      getTitlesWidget: (val, _) {
                        return Text(
                          '${val.toInt()}A',
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 10,
                            fontFamily: 'Inter',
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 20,
                      getTitlesWidget: (val, _) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= readings.length) {
                          return const SizedBox.shrink();
                        }
                        final time = readings[idx].timestamp;
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            DateFormat('HH:mm').format(time),
                            style: const TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 9,
                              fontFamily: 'Inter',
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: (spots.length - 1).toDouble(),
                minY: -10,
                maxY: 12,
                rangeAnnotations: RangeAnnotations(
                  horizontalRangeAnnotations: [
                    HorizontalRangeAnnotation(
                      y1: -5,
                      y2: 5,
                      color: AppTheme.teal.withOpacity(0.07),
                    ),
                  ],
                ),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: 5,
                      color: AppTheme.teal.withOpacity(0.35),
                      strokeWidth: 1,
                      dashArray: [5, 4],
                      label: HorizontalLineLabel(
                        show: true,
                        alignment: Alignment.topRight,
                        labelResolver: (_) => 'Safe Zone',
                        style: const TextStyle(
                          color: AppTheme.teal,
                          fontSize: 9,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    HorizontalLine(
                      y: -5,
                      color: AppTheme.teal.withOpacity(0.35),
                      strokeWidth: 1,
                      dashArray: [5, 4],
                    ),
                  ],
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    curveSmoothness: 0.3,
                    color: isAnomaly ? AppTheme.alertRed : AppTheme.teal,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      checkToShowDot: (spot, _) =>
                          spot == spots.last,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 5,
                          color: isAnomaly
                              ? AppTheme.alertRed
                              : AppTheme.teal,
                          strokeColor: AppTheme.navyDark,
                          strokeWidth: 2,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          (isAnomaly ? AppTheme.alertRed : AppTheme.teal)
                              .withOpacity(0.2),
                          (isAnomaly ? AppTheme.alertRed : AppTheme.teal)
                              .withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              duration: const Duration(milliseconds: 300),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(SensorProvider sensor) {
    final timeAgo = _formatTimeAgo(sensor.lastUpdate);
    return Row(
      children: [
        Expanded(
          child: StatCard(
            icon: Icons.access_time_rounded,
            label: 'Last Update',
            value: timeAgo,
            iconColor: AppTheme.teal,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            icon: sensor.isConnected ? Icons.sensors_rounded : Icons.sensors_off_rounded,
            label: 'Sensor Status',
            value: sensor.isConnected ? 'Online' : 'Offline',
            valueColor: sensor.isConnected ? AppTheme.successGreen : AppTheme.alertRed,
            iconColor: sensor.isConnected ? AppTheme.successGreen : AppTheme.textMuted,
            showIndicator: sensor.isConnected,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            icon: Icons.analytics_rounded,
            label: 'Similarity Score',
            value: '${sensor.similarityScore.toStringAsFixed(1)}%',
            valueColor: sensor.similarityScore > 90
                ? AppTheme.teal
                : AppTheme.warningOrange,
            iconColor: AppTheme.teal,
          ),
        ),
      ],
    );
  }

  String _formatTimeAgo(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inSeconds < 10) return 'Just now';
    if (diff.inSeconds < 60) return '${diff.inSeconds}s ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    return DateFormat('HH:mm').format(time);
  }
}
