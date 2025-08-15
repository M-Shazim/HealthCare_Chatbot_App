import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart'; //
import 'auth/registration_page.dart';
import 'auth/login_page.dart';
import 'splash_screen.dart';
import 'welcome_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'chatbot_screen.dart';
import 'settings_screen.dart';
import 'history_screen.dart';
import 'reminder_screen.dart';
import 'suggested_medication_screen.dart';
import 'report_screen.dart';
import 'appointment_screen.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'models/user_profile.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';


Future<void> main() async {

  WidgetsFlutterBinding.ensureInitialized();
  Hive.initFlutter();

  // Register adapter
  Hive.registerAdapter(UserProfileAdapter());



  await dotenv.load(fileName: ".env");
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: HealthcareChatbotApp(),
    ),
  );
}

class HealthcareChatbotApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Healthcare Chatbot',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.currentTheme, // ✅ dynamic switching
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
        '/home': (context) => HomeScreen(),
        '/Profile': (context) => ProfileScreen(),
        '/Chatbot': (context) => ChatbotScreen(),
        '/Settings': (context) => SettingsScreen(),
        '/History': (context) => HistoryScreen(),
        '/Reminder': (context) => ReminderScreen(),
        '/Suggested_Medication': (context) => SuggestedMedicationScreen(),
        '/Report_generation': (context) => ReportScreen(),
        '/Appointments': (context) => AppointmentScreen(),
      },
    );
  }
}
