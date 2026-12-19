import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/sensor_provider.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/alerts_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/main/screens/main_screen.dart';
import 'features/chat/providers/chat_provider.dart';
import 'core/services/notification_service.dart';
import 'core/providers/admin_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyDmFalrSS8ecis-ggCZbk2U8bP86ABmGJo",
        appId: "1:273908774652:android:7d1565c2c0aaf6f16b8979",
        messagingSenderId: "273908774652",
        projectId: "predictive-iot",
        authDomain: "predictive-iot.firebaseapp.com",
        databaseURL: "https://predictive-iot-default-rtdb.europe-west1.firebasedatabase.app",
        storageBucket: "predictive-iot.firebasestorage.app",
      ),
    );
    debugPrint("✅ Firebase initialisé avec succès !");
  } catch (e) {
    debugPrint("❌ Firebase init error: $e");
  }
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppTheme.navyDark,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const PredictiveMaintenanceApp());
}

class PredictiveMaintenanceApp extends StatelessWidget {
  const PredictiveMaintenanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => SensorProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProxyProvider2<SensorProvider, ChatProvider, AlertsProvider>(
          create: (_) => AlertsProvider(),
          update: (_, sensorProvider, chatProvider, alertsProvider) {
            alertsProvider!.listenToSensor(sensorProvider);
            alertsProvider.setChatProvider(chatProvider);
            return alertsProvider;
          },
        ),
      ],
      child: MaterialApp(
        title: 'Predictive Maintenance',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        navigatorKey: NotificationService.navigatorKey,
        scaffoldMessengerKey: NotificationService.messengerKey,
        initialRoute: '/login',
        routes: {
          '/login': (ctx) => const LoginScreen(),
          '/main': (ctx) => const MainScreen(),
        },
      ),
    );
  }
}
