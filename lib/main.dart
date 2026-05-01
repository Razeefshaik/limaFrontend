import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lima/core/api/api_service.dart';
import 'package:lima/core/providers/data_providers.dart';
import 'package:lima/core/theme/app_theme.dart';
import 'package:lima/utils/auth_gate.dart';

// --- NEW: Function to handle background notifications ---
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Handling a background message: ${message.messageId}");
}

// --- NEW: Setup for Local Notifications ---
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Handle notifications when the app is terminated
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Setup local notifications for Android
  const AndroidInitializationSettings initializationSettingsAndroid =
  AndroidInitializationSettings('@drawable/notification_icon'); // Uses the icon we already added
  const InitializationSettings initializationSettings =
  InitializationSettings(android: initializationSettingsAndroid);
  await flutterLocalNotificationsPlugin.initialize(initializationSettings);

  runApp(
    const ProviderScope(
      child: ArmyApp(),
    ),
  );
}

// --- THIS FUNCTION IS NEW/MOVED ---
// It now handles foreground notifications and sending the token
Future<void> initNotifications(WidgetRef ref) async {
  final messaging = FirebaseMessaging.instance;
  await messaging.requestPermission();

  // Send FCM token to backend
  final token = await messaging.getToken();
  if (token != null) {
    try {
      await ref.read(apiServiceProvider).updateFcmToken(token);
    } catch (e) {
      print('Failed to send FCM token: $e');
    }
  }

  // Listen for foreground messages and display them using the local notifications plugin
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;
    if (notification != null && android != null) {
      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel', // This ID should match the one in your AndroidManifest.xml
            'High Importance Notifications',
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
      );
    }
  });
}


class ArmyApp extends StatelessWidget {
  const ArmyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LIMA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: AuthGate(),
    );
  }
}