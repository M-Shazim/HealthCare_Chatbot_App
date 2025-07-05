import 'package:flutter/material.dart';

class WelcomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade500,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // 🔧 Vertically center
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [

            // 🏷️ Title
            Text(
              'Welcome to HealthTalk',
              style: TextStyle(
                fontSize: 28,                  // 🔧 Title size
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),

            SizedBox(height: 30),

            // 🔧 Styled Disclaimer Title
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.red.shade700,
                  size: 30,
                ),
                SizedBox(width:8),

                Text(
                  'Disclaimer',
                  style: TextStyle(
                    fontSize: 24,                 // 🔧 Disclaimer heading size
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent,   // 🔧 Disclaimer heading color
                  ),
                  //textAlign: TextAlign.center,
                ),
              ],
            ),



            SizedBox(height: 10),

            // ⚠️ Disclaimer paragraph
            Text(
              'This app is for informational purposes only and does not replace professional medical advice. The Medication suggestions rely on the quality and accuracy of data being fed to the model.The app is not liable for any outcomes resulting from its use.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
              textAlign: TextAlign.center,
            ),



            SizedBox(height: 40),

            // 🔧 Instruction text above the button
            Text(
              'Click below button to continue',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),

            SizedBox(height: 16),


            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(context, '/register'); // 🔧 target screen
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: Icon(
                Icons.refresh_rounded, // 🔧 icon added
                color: Colors.black54,
              ),
              label: Text(
                'Continue',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54,
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
