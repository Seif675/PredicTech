import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/alerts_provider.dart';
import '../../../core/models/alert_model.dart';
import '../widgets/alert_card.dart';
import '../widgets/empty_alerts_widget.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AlertsProvider>(
      builder: (ctx, alertsProvider, _) {
        return Scaffold(
          backgroundColor: AppTheme.navyDark,
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(alertsProvider),
                _buildTabBar(),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildAlertList(alertsProvider.alerts),
                      _buildAlertList(alertsProvider.unreadAlerts),
                      _buildAlertList(alertsProvider.resolvedAlerts),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(AlertsProvider alertsProvider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
      decoration: BoxDecoration(
        color: AppTheme.navyDark,
        border: Border(
          bottom: BorderSide(color: AppTheme.cardBorder, width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alerts History',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${alertsProvider.unreadCount} unread alert${alertsProvider.unreadCount == 1 ? '' : 's'}',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: alertsProvider.unreadCount > 0
                        ? AppTheme.alertRed
                        : AppTheme.textMuted,
                    fontWeight: alertsProvider.unreadCount > 0
                        ? FontWeight.w500
                        : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          if (alertsProvider.unreadCount > 0)
            TextButton.icon(
              onPressed: () {
                alertsProvider.acknowledgeAll();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All alerts acknowledged'),
                    backgroundColor: AppTheme.tealDark,
                  ),
                );
              },
              icon: const Icon(
                Icons.done_all_rounded,
                size: 16,
                color: AppTheme.teal,
              ),
              label: const Text(
                'Acknowledge All',
                style: TextStyle(
                  color: AppTheme.teal,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Consumer<AlertsProvider>(
      builder: (ctx, alertsProvider, _) {
        return Container(
          color: AppTheme.navyDark,
          child: TabBar(
            controller: _tabController,
            labelColor: AppTheme.teal,
            unselectedLabelColor: AppTheme.textMuted,
            indicatorColor: AppTheme.teal,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorWeight: 2,
            labelStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w400,
            ),
            tabs: [
              Tab(text: 'All (${alertsProvider.alerts.length})'),
              Tab(text: 'Unread (${alertsProvider.unreadCount})'),
              Tab(text: 'Resolved (${alertsProvider.resolvedAlerts.length})'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlertList(List<AlertModel> alerts) {
    if (alerts.isEmpty) {
      return const EmptyAlertsWidget();
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: alerts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (ctx, idx) {
        return AlertCard(
          alert: alerts[idx],
          onAcknowledge: () {
            context.read<AlertsProvider>().acknowledgeAlert(alerts[idx].id);
          },
        );
      },
    );
  }
}
