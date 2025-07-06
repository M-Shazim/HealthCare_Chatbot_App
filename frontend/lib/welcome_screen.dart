import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


class WelcomeScreen extends StatefulWidget {
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool disclaimerAcknowledged = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFB4DBDC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              // Top Spacing
              SizedBox(height: 60),

              // 🏷️ App Title
              Text(
                'Welcome to HealthTalk',
                style: TextStyle(
                  fontFamily: 'Glacial',
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00687A),
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 40),

              // 🔹 Disclaimer Title
              Text(
                'Disclaimer',
                style: TextStyle(
                  fontFamily: 'Glacial',
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF00687A),
                ),
              ),

              SizedBox(height: 12),

              // 🔹 Disclaimer Text
              Text(
                'This app is for informational purposes only and does not replace professional medical advice. Medication suggestions rely on your input. We are not responsible for any outcomes.',
                style: TextStyle(
                  fontFamily: 'Glacial',
                  fontSize: 16,
                  color: Colors.black87,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 30),

              // ⬇️ Push buttons to bottom
              Spacer(),

              // ✅ Acknowledge Button with Checkmark
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    disclaimerAcknowledged = true;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF00687A),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'I Understand the Disclaimer',
                      style: TextStyle(
                        fontFamily: 'Glacial',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (disclaimerAcknowledged) ...[
                      SizedBox(width: 8),
                      Icon(
                        Icons.check_circle,
                        color: Colors.white,
                        size: 20,
                      ),
                    ],
                  ],
                ),
              ),

              SizedBox(height: 16),

              // ⏭ Continue Button
              ElevatedButton(
                onPressed: disclaimerAcknowledged
                    ? () => Navigator.pushNamed(context, '/register')
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: disclaimerAcknowledged
                      ? Colors.white
                      : Colors.grey.shade400,
                  foregroundColor: disclaimerAcknowledged
                      ? Color(0xFF00687A)
                      : Colors.black38,
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Continue',
                  style: TextStyle(
                    fontFamily: 'Glacial',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),


              ),

              TextButton(
                onPressed: () {
                  // Exit the app
                  Future.delayed(Duration(milliseconds: 100), () {
                    // Delay to ensure smooth exit
                    Navigator.of(context).pop(); // For iOS (optional)
                  });
                  // Android close
                  Future.delayed(Duration(milliseconds: 200), () {
                    SystemNavigator.pop();
                  });
                },
                child: Text(
                  'Decline and Exit',
                  style: TextStyle(
                    fontFamily: 'Glacial',
                    fontSize: 14,
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),


              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
