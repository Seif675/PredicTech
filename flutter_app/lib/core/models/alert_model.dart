enum AlertSeverity { critical, warning }

extension AlertSeverityExtension on AlertSeverity {
  String get label {
    switch (this) {
      case AlertSeverity.critical:
        return 'Critical';
      case AlertSeverity.warning:
        return 'Warning';
    }
  }
}

class AlertModel {
  final String id;
  final DateTime timestamp;
  final double currentValue;
  final AlertSeverity severity;
  final String message;
  final bool isAcknowledged;

  const AlertModel({
    required this.id,
    required this.timestamp,
    required this.currentValue,
    required this.severity,
    required this.message,
    required this.isAcknowledged,
  });

  AlertModel copyWith({
    String? id,
    DateTime? timestamp,
    double? currentValue,
    AlertSeverity? severity,
    String? message,
    bool? isAcknowledged,
  }) {
    return AlertModel(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      currentValue: currentValue ?? this.currentValue,
      severity: severity ?? this.severity,
      message: message ?? this.message,
      isAcknowledged: isAcknowledged ?? this.isAcknowledged,
    );
  }
}
