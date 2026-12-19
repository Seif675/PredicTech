import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/admin_provider.dart';
import '../../../core/providers/sensor_provider.dart';
import '../../../core/providers/alerts_provider.dart';
import '../../../core/models/sensor_status.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _emailController = TextEditingController();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();

  void _showAddTechnicianDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppTheme.navyMid,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Nouveau Technicien', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: _nameController,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Nom Complet',
                    labelStyle: TextStyle(color: AppTheme.textMuted),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.cardBorder)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _emailController,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    labelStyle: TextStyle(color: AppTheme.textMuted),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.cardBorder)),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _passwordController,
                  style: const TextStyle(color: AppTheme.textPrimary),
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Mot de passe',
                    labelStyle: TextStyle(color: AppTheme.textMuted),
                    enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.cardBorder)),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Annuler', style: TextStyle(color: AppTheme.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.teal,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () async {
                final adminProvider = Provider.of<AdminProvider>(context, listen: false);
                final success = await adminProvider.addTechnician(
                  _emailController.text,
                  _nameController.text,
                  _passwordController.text,
                );
                if (success) {
                  Navigator.of(ctx).pop();
                  _nameController.clear();
                  _emailController.clear();
                  _passwordController.clear();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Technicien ajouté avec succès', style: TextStyle(color: Colors.white)), backgroundColor: AppTheme.successGreen),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(adminProvider.errorMessage), backgroundColor: AppTheme.alertRed),
                  );
                }
              },
              child: const Text('Ajouter', style: TextStyle(color: AppTheme.navyDark, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  void _showEditTechnicianDialog(Map<String, dynamic> tech, AdminProvider admin) {
    final editNameController = TextEditingController(text: tech['name']);
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppTheme.navyMid,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Modifier Technicien', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: editNameController,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Nouveau Nom',
                  labelStyle: TextStyle(color: AppTheme.textMuted),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.cardBorder)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Annuler', style: TextStyle(color: AppTheme.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.teal, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              onPressed: () {
                admin.updateTechnician(tech['uid'], editNameController.text);
                Navigator.of(ctx).pop();
              },
              child: const Text('Enregistrer', style: TextStyle(color: AppTheme.navyDark, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.navyDark,
      appBar: AppBar(
        backgroundColor: AppTheme.navyDark,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.menu, color: AppTheme.teal),
            SizedBox(width: 15),
            Text('Admin Management', style: TextStyle(color: AppTheme.teal, fontWeight: FontWeight.bold, fontSize: 22)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              backgroundColor: AppTheme.teal.withOpacity(0.2),
              child: const Icon(Icons.person, color: AppTheme.teal),
            ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTechnicianDialog,
        backgroundColor: AppTheme.teal,
        child: const Icon(Icons.add, color: AppTheme.navyDark, size: 30),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOverviewSection(),
            const SizedBox(height: 25),
            _buildSectionTitle('Motor Sensors'),
            const SizedBox(height: 15),
            _buildSensorsList(),
            const SizedBox(height: 25),
            _buildSectionTitle('Technicians'),
            const SizedBox(height: 15),
            _buildTechniciansList(),
            const SizedBox(height: 80), // Padding for FAB
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppTheme.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildOverviewSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.navyMid,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.cardBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'System Overview',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  Icon(Icons.trending_up, color: AppTheme.teal, size: 20),
                  const SizedBox(width: 5),
                  Icon(Icons.bar_chart, color: AppTheme.teal, size: 20),
                ],
              )
            ],
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Consumer<SensorProvider>(
                builder: (ctx, sensor, _) {
                  // If MQTT is not connected yet, assume 0
                  final score = sensor.status == SensorStatus.offline ? 0.0 : sensor.similarityScore;
                  final percentage = score.toInt();
                  return _buildGauge(
                    percentage: percentage,
                    title: 'Motor Health Score',
                    color: AppTheme.teal,
                    isPercentage: true,
                  );
                },
              ),
              Consumer<AlertsProvider>(
                builder: (ctx, alerts, _) {
                  return _buildGauge(
                    percentage: alerts.unreadCount,
                    title: 'Active Alerts',
                    color: AppTheme.warningOrange,
                    isPercentage: false,
                    max: 10, // Assuming 10 is a "full" gauge for alerts visually
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGauge({required int percentage, required String title, required Color color, required bool isPercentage, int max = 100}) {
    double fillRatio = percentage / max;
    if (fillRatio > 1.0) fillRatio = 1.0;
    
    return Column(
      children: [
        SizedBox(
          width: 140,
          height: 75,
          child: CustomPaint(
            painter: HalfCircleGaugePainter(
              color: color,
              backgroundColor: AppTheme.cardBorder,
              percentage: fillRatio,
            ),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 5.0),
                child: Text(
                  isPercentage ? '$percentage%' : '$percentage',
                  style: TextStyle(
                    color: color,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.textMuted,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSensorsList() {
    return Consumer<SensorProvider>(
      builder: (ctx, sensor, _) {
        final isOnline = sensor.isConnected;
        String statusText = 'Hors ligne';
        Color statusColor = AppTheme.alertRed;
        
        if (isOnline) {
          if (sensor.status == SensorStatus.anomaly) {
            statusText = 'Anomalie';
            statusColor = AppTheme.alertRed;
          } else {
            statusText = 'En ligne';
            statusColor = AppTheme.successGreen;
          }
        }
        
        return Column(
          children: [
            _buildSensorCard(
              id: 'MOT-01',
              name: 'Moteur Principal',
              status: statusText,
              statusColor: statusColor,
            ),
          ],
        );
      }
    );
  }

  Widget _buildSensorCard({required String id, required String name, required String status, required Color statusColor}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.navyMid,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder, width: 1),
      ),
      child: Row(
        children: [
          Icon(Icons.settings_suggest, color: AppTheme.teal, size: 28),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sensor ID: $id ($name)', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(status, style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildActionIcon(Icons.edit, AppTheme.teal),
              const SizedBox(width: 8),
              _buildActionIcon(Icons.add_circle_outline, AppTheme.textSecondary),
              const SizedBox(width: 8),
              _buildActionIcon(Icons.delete_outline, AppTheme.textSecondary),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildTechniciansList() {
    return Consumer<AdminProvider>(
      builder: (ctx, admin, child) {
        if (admin.errorMessage.isNotEmpty) {
          return Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.alertRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.alertRed.withOpacity(0.5)),
              ),
              child: Text(
                admin.errorMessage, 
                style: const TextStyle(color: AppTheme.alertRed),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        if (admin.isLoading && admin.technicians.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.teal));
        }

        if (admin.technicians.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.navyMid,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.cardBorder, width: 1),
            ),
            child: const Center(
              child: Text('Aucun technicien trouvé.', style: TextStyle(color: AppTheme.textMuted)),
            ),
          );
        }

        return ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: admin.technicians.length,
          itemBuilder: (ctx, i) {
            final tech = admin.technicians[i];
            return _buildTechnicianCard(tech, admin);
          },
        );
      },
    );
  }

  Widget _buildTechnicianCard(Map<String, dynamic> tech, AdminProvider admin) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.navyMid,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.cardBorder, width: 1),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppTheme.teal.withOpacity(0.2),
            radius: 22,
            child: Text(
              tech['name']?.substring(0, 1).toUpperCase() ?? 'T',
              style: const TextStyle(color: AppTheme.teal, fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tech['name'] ?? 'Sans nom', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text('Technician', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () => _showEditTechnicianDialog(tech, admin),
                child: _buildActionIcon(Icons.edit, AppTheme.teal),
              ),
              const SizedBox(width: 8),
              _buildActionIcon(Icons.add_circle_outline, AppTheme.textSecondary),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppTheme.navyMid,
                      title: const Text('Supprimer ?', style: TextStyle(color: AppTheme.textPrimary)),
                      content: const Text('Voulez-vous vraiment bloquer cet accès technicien ?', style: TextStyle(color: AppTheme.textMuted)),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          child: const Text('Annuler', style: TextStyle(color: AppTheme.textMuted)),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.alertRed),
                          onPressed: () {
                            admin.removeTechnician(tech['uid']);
                            Navigator.of(ctx).pop();
                          },
                          child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                },
                child: _buildActionIcon(Icons.delete_outline, AppTheme.alertRed),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildActionIcon(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }
}

// Custom Painter for the Half Circle Gauge
class HalfCircleGaugePainter extends CustomPainter {
  final Color color;
  final Color backgroundColor;
  final double percentage; // 0.0 to 1.0

  HalfCircleGaugePainter({
    required this.color,
    required this.backgroundColor,
    required this.percentage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 12.0;
    final radius = (size.width - strokeWidth) / 2;
    final center = Offset(size.width / 2, size.height);

    // Draw background arc
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
      
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi, // Start angle (180 degrees)
      pi, // Sweep angle (180 degrees)
      false,
      bgPaint,
    );

    // Draw foreground arc
    final fgPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
      
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      pi, // Start angle
      pi * percentage, // Sweep angle based on percentage
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant HalfCircleGaugePainter oldDelegate) {
    return oldDelegate.percentage != percentage ||
           oldDelegate.color != color ||
           oldDelegate.backgroundColor != backgroundColor;
  }
}
