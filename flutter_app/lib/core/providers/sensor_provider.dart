import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../models/sensor_reading.dart';
import '../models/sensor_status.dart';

class SensorProvider extends ChangeNotifier {
  static const String _broker   = 'YOUR_CLUSTER.s1.eu.hivemq.cloud';
  static const int    _portWS   = 8884;
  static const int    _portTCP  = 8883;
  static const String _user     = 'YOUR_HIVEMQ_USER';
  static const String _pass     = 'YOUR_HIVEMQ_PASSWORD';
  static const String _topicStatus = 'iot/moteur/status';
  static const String _topicAlerte = 'iot/moteur/alerte';

  final List<SensorReading> _readings = [];
  SensorStatus _status          = SensorStatus.normal;
  double       _currentValue    = 0.0;
  double       _similarityScore = 100.0;
  DateTime     _lastUpdate      = DateTime.now();
  bool         _isConnected     = false;
  String       _connStatus      = 'Deconnecte';
  MqttClient?  _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _updatesSub;

  List<SensorReading> get readings         => List.unmodifiable(_readings);
  SensorStatus        get status           => _status;
  double              get currentValue     => _currentValue;
  double              get similarityScore  => _similarityScore;
  DateTime            get lastUpdate       => _lastUpdate;
  bool                get isConnected      => _isConnected;
  String              get connectionStatus => _connStatus;

  SensorProvider() {
    debugPrint('[SENSOR] Initialisation...');
    _connectMQTT();
  }

  Future<void> _connectMQTT() async {
    final String clientId =
        'flutter_${DateTime.now().millisecondsSinceEpoch}';

    debugPrint('[MQTT] Démarrage | clientId=$clientId');

    try {
      final c = MqttServerClient.withPort(_broker, clientId, _portTCP);
      c.secure               = true;
      c.onBadCertificate     = (dynamic cert) => true;
      c.setProtocolV311();
      c.logging(on: false);
      c.keepAlivePeriod      = 30;
      c.connectTimeoutPeriod = 15000;
      c.autoReconnect        = true;
      c.onConnected          = _onConnected;
      c.onDisconnected       = _onDisconnected;
      c.onAutoReconnect      = _onAutoReconnect;
      c.connectionMessage    = MqttConnectMessage()
          .withClientIdentifier(clientId)
          .authenticateAs(_user, _pass)
          .startClean();
      _client = c;

      _connStatus = 'Connexion...';
      notifyListeners();

      debugPrint('[MQTT] → connect() TCP en cours...');
      await _client!.connect();

      if (_client!.connectionStatus?.state == MqttConnectionState.connected) {
        debugPrint('[MQTT] ✅ CONNECTÉ TCP !');
      } else {
        debugPrint('[MQTT] ❌ Échec état: ${_client!.connectionStatus}');
        _client!.disconnect();
        _scheduleRetry();
      }

    } catch (e) {
      debugPrint('[MQTT] ❌ EXCEPTION: $e');
      _isConnected = false;
      _connStatus  = 'Erreur: $e';
      notifyListeners();
      _client?.disconnect();
      _scheduleRetry();
    }
  }

  void _scheduleRetry() {
    debugPrint('[MQTT] Retry dans 5s...');
    Future.delayed(const Duration(seconds: 5), _connectMQTT);
  }

  void _onConnected() {
    debugPrint('[MQTT] ✅ Callback onConnected !');
    _isConnected = true;
    _connStatus  = 'Connecté HiveMQ ✅';
    notifyListeners();

    _client!.subscribe(_topicStatus, MqttQos.atLeastOnce);
    _client!.subscribe(_topicAlerte, MqttQos.atLeastOnce);
    debugPrint('[MQTT] Abonné à $_topicStatus + $_topicAlerte');

    // Un seul listener, même après une reconnexion automatique
    _updatesSub?.cancel();
    _updatesSub = _client!.updates!.listen((List<MqttReceivedMessage<MqttMessage>> msgs) {
      for (final msg in msgs) {
        final payload = MqttPublishPayload.bytesToStringAsString(
            (msg.payload as MqttPublishMessage).payload.message);
        debugPrint('[MQTT] 📥 ${msg.topic}: $payload');
        _handleMessage(msg.topic, payload);
      }
    });
  }

  void _onDisconnected() {
    debugPrint('[MQTT] ❌ Callback onDisconnected');
    _isConnected = false;
    _connStatus  = 'Déconnecté';
    notifyListeners();
  }

  void _onAutoReconnect() {
    debugPrint('[MQTT] 🔄 Auto-reconnexion en cours...');
    _connStatus = 'Reconnexion...';
    notifyListeners();
  }

  // Lit un nombre même s'il arrive en texte ("2.34") ou en nombre (2.34)
  double _num(dynamic v, double def) {
    if (v == null) return def;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? def;
  }

  /// Messages envoyés par la passerelle ESP8266 :
  ///  iot/moteur/status : {"status":"NOMINAL|ANOMALY","courant":2.34,"similarite":97,...}
  ///  iot/moteur/alerte : {"message":"ANOMALIE DETECTEE","courant":2.34}
  void _handleMessage(String topic, String raw) {
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      _lastUpdate = DateTime.now();

      if (topic == _topicAlerte) {
        // Alerte explicite : on force l'état anomalie
        _currentValue = _num(data['courant'], _currentValue);
        _status = SensorStatus.anomaly;
        notifyListeners();
        debugPrint('[ALERTE] Moteur Anomalie (topic alerte) !');
        return;
      }

      _currentValue    = _num(data['courant'] ?? data['vibration_rms'], 0);
      _similarityScore = _num(data['similarite'] ?? data['similarity_score'], 100);

      final st = (data['status'] ?? '').toString().toUpperCase();
      final oldStatus = _status;
      if (st == 'ANOMALY') {
        _status = SensorStatus.anomaly;
      } else if (st == 'NOMINAL') {
        _status = SensorStatus.normal;
      } else {
        // Ancien format sans "status" : on se base sur le seuil de similarité
        _status = _similarityScore < 80 ? SensorStatus.anomaly : SensorStatus.normal;
      }

      if (_readings.length > 50) _readings.removeAt(0);
      _readings.add(SensorReading(timestamp: _lastUpdate, value: _currentValue));

      notifyListeners();

      if (oldStatus != _status && _status == SensorStatus.anomaly) {
        debugPrint('[ALERTE] Moteur Anomalie !');
      }
    } catch (e) {
      debugPrint('[JSON Erreur] Impossible de parser le message: $e');
    }
  }

  void triggerAnomaly() {
    _status = SensorStatus.anomaly;
    _currentValue = 15.0;
    _lastUpdate = DateTime.now();
    _readings.add(SensorReading(timestamp: _lastUpdate, value: _currentValue));
    notifyListeners();
  }

  void resetToNormal() {
    _status = SensorStatus.normal;
    _currentValue = 2.0;
    _lastUpdate = DateTime.now();
    _readings.add(SensorReading(timestamp: _lastUpdate, value: _currentValue));
    notifyListeners();
  }

  @override
  void dispose() {
    _updatesSub?.cancel();
    _client?.disconnect();
    super.dispose();
  }
}
