import 'package:flutter/material.dart';
//import 'package:intl/intl.dart';
import 'registration_page.dart';
import 'login_page.dart';
import 'splash_screen.dart';
import 'welcome_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'chatbot_screen.dart';
import 'settings_screen.dart';
import 'history_screen.dart';
import 'reminder_screen.dart';
void main() {
  runApp(HealthcareChatbotApp());
}

class HealthcareChatbotApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Healthcare Chatbot',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.teal),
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


      },
    );
  }
}