import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/alert_model.dart';
import '../models/sensor_status.dart';
import '../services/notification_service.dart';
import 'sensor_provider.dart';
import '../../features/chat/providers/chat_provider.dart';

class AlertsProvider extends ChangeNotifier {
  final List<AlertModel> _alerts = [];
  SensorProvider? _sensorProvider;
  ChatProvider? _chatProvider;
  DateTime? _lastAlertTime;
  double _lastAlertValue = 0.0;

  List<AlertModel> get alerts => List.unmodifiable(_alerts);
  List<AlertModel> get unreadAlerts =>
      _alerts.where((a) => !a.isAcknowledged).toList();
  List<AlertModel> get resolvedAlerts =>
      _alerts.where((a) => a.isAcknowledged).toList();
  int get unreadCount => _alerts.where((a) => !a.isAcknowledged).length;

  AlertsProvider() {
    _generateMockAlerts();
  }

  void listenToSensor(SensorProvider sensorProvider) {
    if (_sensorProvider == sensorProvider) return;
    _sensorProvider?.removeListener(_onSensorUpdate);
    _sensorProvider = sensorProvider;
    _sensorProvider!.addListener(_onSensorUpdate);
  }

  void setChatProvider(ChatProvider chatProvider) {
    _chatProvider = chatProvider;
  }

  void _onSensorUpdate() {
    if (_sensorProvider == null) return;

    final isAnomaly = _sensorProvider!.status == SensorStatus.anomaly;
    final currentValue = _sensorProvider!.currentValue;
    final similarity = _sensorProvider!.similarityScore;

    if (isAnomaly) {
      final now = DateTime.now();
      
      bool shouldTrigger = _lastAlertTime == null || 
                          now.difference(_lastAlertTime!).inSeconds >= 15 ||
                          (currentValue - _lastAlertValue).abs() > 1.0;

      if (shouldTrigger) {
        addNewAnomaly(currentValue, similarity);
        
        NotificationService.showAlarmBanner(
          title: '🚨 ANOMALIE DÉTECTÉE — ACS712',
          message: 'Similarité NanoEdge AI : ${similarity.toStringAsFixed(0)}%  (Seuil : 80%)',
          currentValue: currentValue,
        );

        // Envoyer une alerte dans le chat de groupe
        _chatProvider?.sendSystemAlert(
          '🚨 **ANOMALIE DÉTECTÉE (Moteur Principal)**\nCourant : ${currentValue.toStringAsFixed(2)}A\nSimilarité NanoEdge AI : ${similarity.toStringAsFixed(0)}%'
        );
        
        _lastAlertTime = now;
        _lastAlertValue = currentValue;
      }
    } else {
      _lastAlertTime = null;
    }
  }

  void _playAlarmSound() async {
    try {
      // Vibration + son système intégré Android (aucun package externe)
      for (int i = 0; i < 5; i++) {
        await HapticFeedback.vibrate();          // Vibration
        await SystemSound.play(SystemSoundType.alert); // Son système
        await Future.delayed(const Duration(milliseconds: 500));
      }
    } catch (e) {
      debugPrint('Erreur alarme: $e');
    }
  }

  void _generateMockAlerts() {
    final now = DateTime.now();
    _alerts.addAll([
      AlertModel(
        id: '3',
        timestamp: now.subtract(const Duration(hours: 1, minutes: 15)),
        currentValue: 7.4,
        severity: AlertSeverity.critical,
        message: 'Motor 3 — High current spike',
        isAcknowledged: true,
      ),
      AlertModel(
        id: '4',
        timestamp: now.subtract(const Duration(hours: 2, minutes: 40)),
        currentValue: 5.9,
        severity: AlertSeverity.warning,
        message: 'Motor 2 — Abnormal current detected',
        isAcknowledged: true,
      ),
      AlertModel(
        id: '5',
        timestamp: now.subtract(const Duration(hours: 4)),
        currentValue: 9.2,
        severity: AlertSeverity.critical,
        message: 'Motor 1 — Overcurrent detected, maintenance required',
        isAcknowledged: true,
      ),
    ]);
  }

  void addAlert(AlertModel alert) {
    _alerts.insert(0, alert);
    notifyListeners();
  }

  void acknowledgeAlert(String id) {
    final index = _alerts.indexWhere((a) => a.id == id);
    if (index != -1) {
      _alerts[index] = _alerts[index].copyWith(isAcknowledged: true);
      notifyListeners();
    }
  }

  void acknowledgeAll() {
    for (int i = 0; i < _alerts.length; i++) {
      _alerts[i] = _alerts[i].copyWith(isAcknowledged: true);
    }
    notifyListeners();
  }

  void addNewAnomaly(double currentValue, [double similarity = 0]) {
    final severity =
        currentValue > 8.0 ? AlertSeverity.critical : AlertSeverity.warning;
    final alert = AlertModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      currentValue: currentValue,
      severity: severity,
      message:
          'ACS712 Sensor — ${severity == AlertSeverity.critical ? "🚨 CRITICAL" : "⚠️ WARNING"} anomaly detected | Similarity: ${similarity.toStringAsFixed(0)}%',
      isAcknowledged: false,
    );
    addAlert(alert);
  }

  @override
  void dispose() {
    _sensorProvider?.removeListener(_onSensorUpdate);
    super.dispose();
  }
}
