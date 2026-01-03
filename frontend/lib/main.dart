import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart'; //
import 'auth/registration_page.dart';
import 'auth/login_page.dart';
import 'screens/splash_screen.dart';
import 'welcome_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/chatbot_screen.dart';
// import 'screens/web_view_screen.dart';
import 'settings_screen.dart';
import 'history_screen.dart';
import 'screens/reminder_screen.dart';
import 'suggested_medication_screen.dart';
import 'screens/report_screen.dart';
import 'screens/appointment_screen.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'models/user_profile.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riverpod;
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'firebase_options.dart';

import 'auth/forgot_password.dart';
import 'auth/reset_password.dart';
import 'services/preferences_service.dart'; // ✅ NEW: Import PreferencesService

// import 'package:flutter_downloader/flutter_downloader.dart';

// Create a FlutterLocalNotificationsPlugin instance
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
FlutterLocalNotificationsPlugin();

// Define a notification channel for Android
const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'high_importance_channel', // id
  'High Importance Notifications', // title
  description: 'This channel is used for important notifications.', // description
  importance: Importance.high,
);

// This function must be a top-level function
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("Handling a background message: ${message.messageId}");
}

// ✅ Add the download callback function
@pragma('vm:entry-point')
void downloadCallback(String id, int status, int progress) {
  // This is where you can add logic to update UI if needed.
  // For now, it will simply handle the background download and notification.
}


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(UserProfileAdapter());
  await dotenv.load(fileName: ".env");
  
  // ✅ Initialize PreferencesService
  await PreferencesService.init();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  // ✅ Register the background message handler
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // ✅ Initialize the notification plugin and create the channel
  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);

  // ✅ Initialize flutter_downloader and register the download callback
  // await FlutterDownloader.initialize(
  //   debug: true,
  //   ignoreSsl: true,
  // );
  // FlutterDownloader.registerCallback(downloadCallback);

  // ✅ Listen for foreground messages and show a local notification
  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    print('Got a message whilst in the foreground!');
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && android != null) {
      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            icon: 'launch_background',
          ),
        ),
      );
    }
  });

  runApp(
    riverpod.ProviderScope( // only Riverpod
      child: HealthcareChatbotApp(),
    ),
  );
}


class HealthcareChatbotApp extends riverpod.ConsumerWidget {
  @override
  Widget build(BuildContext context, riverpod.WidgetRef ref) {
    final theme = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Healthcare Chatbot',
      debugShowCheckedModeBanner: false,
      themeMode: theme.currentTheme, // ✅ dynamic switching
      theme: ThemeData(
        scaffoldBackgroundColor: Color(0xFFB4DBDC),
        primaryColor: Color(0xFF00687A),
        fontFamily: 'Glacial',
        textTheme: ThemeData.light().textTheme.copyWith(
          headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFF00687A),
          ),
          bodyLarge: TextStyle(
            fontSize: 18,
            color: Color(0xFF00687A),
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            color: Color(0xFF00687A),
          ),
        ),
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.teal).copyWith(
          primary: Color(0xFF00687A),
          secondary: Colors.tealAccent,
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Color(0xFF1A1A1A),
        primaryColor: Colors.tealAccent.shade400,
        fontFamily: 'Glacial',
        textTheme: ThemeData.dark().textTheme.copyWith(
          headlineLarge: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.tealAccent,
          ),
          bodyLarge: TextStyle(
            fontSize: 18,
            color: Colors.white,
          ),
          bodyMedium: TextStyle(
            fontSize: 16,
            color: Colors.white70,
          ),
        ),
        colorScheme: ColorScheme.dark().copyWith(
          primary: Colors.tealAccent,
          secondary: Colors.tealAccent,
        ),
      ),
      home: SplashScreen(),
      routes: {
        '/splash': (context) => SplashScreen(),
        '/welcome': (context) => WelcomeScreen(),
        '/register': (context) => RegistrationPage(),
        '/login': (context) => LoginPage(),
        '/reset-password': (context) => ResetPasswordPage(uid: '', token: ''),
        '/forgot-password': (context) => ForgotPasswordPage(),
        '/home': (context) => HomeScreen(),
        '/Profile': (context) => ProfileScreen(),
        '/Chatbot': (context) => ChatbotScreen(),
        '/Settings': (context) => SettingsScreen(),
        '/History': (context) => HistoryScreen(),
        '/Reminder': (context) => ReminderScreen(),
        '/Suggested_Medication': (context) => SuggestedMedicationScreen(),
        '/Report_generation': (context) => ReportScreen(),
        '/Appointments': (context) => AppointmentScreen(),
        // '/webview': (context) => const WebViewScreen(url: 'https://google.com'),
      },
    );
  }
}
