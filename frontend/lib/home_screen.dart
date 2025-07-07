import 'package:flutter/material.dart';
import 'dart:ui';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _onDrawerItemTap(String routeName) {
    Navigator.pop(context);
    if (routeName.startsWith('/')) {
      Navigator.pushNamed(context, routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.primaryColor,
        elevation: 4,
        leading: Builder(
          builder: (context) => Padding(
            padding: const EdgeInsets.only(left: 12),
            child: GestureDetector(
              onTap: () => Scaffold.of(context).openDrawer(),
              child: CircleAvatar(
                backgroundColor: isDark ? Colors.grey.shade800 : Colors.white,
                child: Icon(Icons.menu_open, color: theme.primaryColor),
              ),
            ),
          ),
        ),
        title: Text(
          'HealthTalk',
          style: TextStyle(
            fontFamily: 'Glacial',
            color: Colors.white,
          ),
        ),
      ),
      drawer: _buildDrawer(context),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome section
            Text(
              "Hello, User 👋",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Glacial'),
            ),
            SizedBox(height: 6),
            Text(
              "How can we help you today?",
              style: TextStyle(fontSize: 16, color: theme.textTheme.bodyMedium!.color),
            ),
            SizedBox(height: 20),

            // Quick action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _actionCard(Icons.chat_bubble, "Chat", '/Chatbot'),
                _actionCard(Icons.notifications, "Reminders", '/Reminder'),
                _actionCard(Icons.history, "History", '/History'),
                _actionCard(Icons.person, "Profile", '/Profile'),
              ],
            ),
            SizedBox(height: 24),

            // Today's appointment
            Text("Today's Appointment", style: theme.textTheme.titleMedium),
            SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              color: theme.cardColor,
              elevation: 4,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.primaryColor,
                  child: Icon(Icons.local_hospital, color: Colors.white),
                ),
                title: Text("Dr. Sarah Khan", style: theme.textTheme.bodyLarge),
                subtitle: Text("2:30 PM - Cardiologist"),
                trailing: Icon(Icons.arrow_forward_ios, size: 16),
              ),
            ),
            SizedBox(height: 24),

            // Health tips
            Text("Health Tips", style: theme.textTheme.titleMedium),
            SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 3,
              color: isDark ? Colors.teal.shade900 : Colors.teal.shade50,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("💧 Stay Hydrated", style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text("Drinking enough water is essential for maintaining energy and health."),
                  ],
                ),
              ),
            ),
            SizedBox(height: 8),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 3,
              color: isDark ? Colors.teal.shade900 : Colors.teal.shade50,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("🥗 Eat Balanced Meals", style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text("Include fruits, vegetables, and proteins in your diet."),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionCard(IconData icon, String label, String route) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        width: 80,
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: Theme.of(context).primaryColor),
            SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    final theme = Theme.of(context);
    return Drawer(
      backgroundColor: Colors.transparent,
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                color: theme.cardColor.withOpacity(0.85),
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ListView(
                children: [
                  DrawerHeader(
                    decoration: BoxDecoration(color: Colors.transparent),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: theme.primaryColor,
                          child: Icon(Icons.person, size: 36, color: Colors.white),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Welcome, User!',
                          style: TextStyle(
                            fontFamily: 'Glacial',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: theme.primaryColor,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Let’s take care of your health.',
                          style: TextStyle(
                            fontFamily: 'Glacial',
                            fontSize: 14,
                            color: theme.textTheme.bodyMedium!.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _drawerItem(Icons.home, 'Home', 'Home'),
                  _drawerItem(Icons.person, 'Profile', '/Profile'),
                  _drawerItem(Icons.smart_toy, 'Chatbot', '/Chatbot'),
                  _drawerItem(Icons.medical_services, 'Suggested Medication', '/Suggested_Medication'),
                  _drawerItem(Icons.notifications, 'Reminder', '/Reminder'),
                  _drawerItem(Icons.history, 'Patient History', '/History'),
                  _drawerItem(Icons.insert_drive_file, 'Report', '/Report_generation'),
                  _drawerItem(Icons.calendar_today, 'Appointments', '/Appointments'),
                  _drawerItem(Icons.settings, 'Settings', '/Settings'),
                  Divider(),
                  _drawerItem(Icons.logout, 'Logout', '/login'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, String routeName) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).primaryColor),
      title: Text(
        title,
        style: TextStyle(
          fontFamily: 'Glacial',
          fontSize: 16,
          color: Theme.of(context).textTheme.bodyLarge!.color,
        ),
      ),
      onTap: () => _onDrawerItemTap(routeName),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      hoverColor: Theme.of(context).primaryColor.withOpacity(0.1),
    );
  }
}
