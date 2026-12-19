import 'chat_message.dart';

enum AlertSeverity { critical, warning, alert, notice }

class InterventionChat {
  final String id;
  final String machineName;
  final String description;
  final AlertSeverity severity;
  final DateTime lastActivity;
  final List<ChatMessage> messages;
  int unreadCount;
  bool isResolved;

  InterventionChat({
    required this.id,
    required this.machineName,
    required this.description,
    required this.severity,
    required this.lastActivity,
    required this.messages,
    this.unreadCount = 0,
    this.isResolved = false,
  });

  String get severityLabel {
    switch (severity) {
      case AlertSeverity.critical: return 'Critical';
      case AlertSeverity.warning:  return 'Warning';
      case AlertSeverity.alert:    return 'Alert';
      case AlertSeverity.notice:   return 'Notice';
    }
  }
}
