enum SensorStatus { normal, anomaly, offline }

extension SensorStatusExtension on SensorStatus {
  String get label {
    switch (this) {
      case SensorStatus.normal:
        return 'Normal';
      case SensorStatus.anomaly:
        return 'Anomaly Detected';
      case SensorStatus.offline:
        return 'Offline';
    }
  }

  bool get isNormal => this == SensorStatus.normal;
  bool get isAnomaly => this == SensorStatus.anomaly;
  bool get isOffline => this == SensorStatus.offline;
}
