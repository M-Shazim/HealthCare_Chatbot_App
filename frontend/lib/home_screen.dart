import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  void _onDrawerItemTap(String routeName) {
    Navigator.pop(context); // Close the drawer
    Navigator.pushNamed(context, routeName);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Navigated to $routeName')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('HealthTalk'),
        backgroundColor: Colors.teal.shade700,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.teal.shade700),
        child: SingleChildScrollView( // ✅ Wrap content to avoid overflow
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white, size: 20),
                      onPressed: () => Navigator.of(context).pop(), // 👈 closes the drawer
                      //tooltip: 'Close Menu',
                    ),
                  ),
                  //SizedBox(height: 6),
                  Icon(Icons.account_circle, size: 64, color: Colors.white),
                  //SizedBox(height: 6),
                  Text('Welcome User', style: TextStyle(color: Colors.white, fontSize: 20)),
                ],
              ),
            ),

    ),
            ListTile(
              leading: Icon(Icons.home),
              title: Text('Home'),
              onTap: () => _onDrawerItemTap('Home'),
            ),
            ListTile(
              leading: Icon(Icons.person),
              title: Text('Profile'),
              onTap: () => _onDrawerItemTap('/Profile'),
            ),
            ListTile(
              leading: Icon(Icons.smart_toy_rounded),
              title: Text('Chatbot'),
              onTap: () => _onDrawerItemTap('/Chatbot'),
            ),
            ListTile(
              leading: Icon(Icons.medical_services),
              title: Text('Suggested Medication'),
              onTap: () => _onDrawerItemTap('Suggested Medication'),
            ),
            ListTile(
              leading: Icon(Icons.notifications),
              title: Text('Reminder'),
              onTap: () => _onDrawerItemTap('Reminder'),
            ),
            ListTile(
              leading: Icon(Icons.history_rounded),
              title: Text('Patient History'),
              onTap: () => _onDrawerItemTap('Patient History'),
            ),
            ListTile(
              leading: Icon(Icons.insert_drive_file_rounded),
              title: Text('Report'),
              onTap: () => _onDrawerItemTap('Generate Report'),
            ),
            ListTile(
              leading: Icon(Icons.calendar_today),
              title: Text('Appointments'),
              onTap: () => _onDrawerItemTap('Appointments'),
            ),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Settings'),
              onTap: () => _onDrawerItemTap('Settings'),
            ),
            Divider(),
            ListTile(
              leading: Icon(Icons.logout),
              title: Text('Logout'),
              onTap: () => _onDrawerItemTap('Logout'),
            ),
          ],
        ),
      ),

    );
  }
}
