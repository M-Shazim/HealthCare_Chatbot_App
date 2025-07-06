import 'package:flutter/material.dart';
import 'dart:async';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Navigate to RegistrationPage after 3 seconds
    Timer(Duration(seconds: 5), () {
      Navigator.pushReplacementNamed(context, '/welcome');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade500,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            // ✅ 🏷️ Title
            Text(
              'HealthTalk',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.teal.shade900,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 12),

            // ✅ 📝 Subtitle
            Text(
              'Your health assistant at your fingertips',
              style: TextStyle(
                fontSize: 24,
                color: Colors.teal.shade900,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 30),


            // ✅ 🖼️ Add image from assets or network
            Center(
              child: Image.asset(
                'assets/Splash Image.png', // 👈 Change this path as per your asset
                height: 160,  // 🔧 control image height
                width: 300,   // 🔧 control image width
                fit: BoxFit.contain,
              )

            ),

            SizedBox(height: 30),

            // 🔄 Loading Indicator
            CircularProgressIndicator(
              color: Colors.teal.shade700,
            ),
          ],
        ),
      ),
    );
  }
}
