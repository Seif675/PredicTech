import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';

class NotificationService {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();
      
  static const platform = MethodChannel('com.industrial.predictive_maintenance/alarm');

  /// Affiche une bannière d'alarme + vibration + son système
  static void showAlarmBanner({
    required String title,
    required String message,
    required double currentValue,
  }) {
    // Vibration + son système (intégré Flutter, aucun package)
    _playAlarm();

    // Afficher via ScaffoldMessenger (100% fiable)
    messengerKey.currentState?.clearSnackBars();
    messengerKey.currentState?.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 8),
        padding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(12),
        content: _AlarmContent(
          title: title,
          message: message,
          currentValue: currentValue,
          onDismiss: () => messengerKey.currentState?.clearSnackBars(),
        ),
      ),
    );
  }

  static void _playAlarm() async {
    try {
      // Démarrer l'alarme native
      await platform.invokeMethod('playAlarm');
      
      // Faire vibrer le téléphone plusieurs fois
      for (int i = 0; i < 8; i++) {
        await HapticFeedback.vibrate();
        await Future.delayed(const Duration(milliseconds: 750));
      }
      
      // Arrêter l'alarme après 6 secondes
      await platform.invokeMethod('stopAlarm');
    } catch (e) {
      debugPrint("Erreur avec l'alarme native : $e");
    }
  }
}

class _AlarmContent extends StatefulWidget {
  final String title;
  final String message;
  final double currentValue;
  final VoidCallback onDismiss;

  const _AlarmContent({
    required this.title,
    required this.message,
    required this.currentValue,
    required this.onDismiss,
  });

  @override
  State<_AlarmContent> createState() => _AlarmContentState();
}

class _AlarmContentState extends State<_AlarmContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFB71C1C), Color(0xFFE63946)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.alertRed.withOpacity(0.7),
            blurRadius: 24,
            spreadRadius: 4,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icône pulsante
          ScaleTransition(
            scale: _pulseAnim,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Texte
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.message,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '⚡ Courant : ${widget.currentValue.toStringAsFixed(2)} A',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          // Bouton fermer
          GestureDetector(
            onTap: widget.onDismiss,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.close_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
