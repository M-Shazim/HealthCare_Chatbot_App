import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // ✅ Import Riverpod
import 'theme_provider.dart'; // Adjust path if needed

class SettingsScreen extends ConsumerStatefulWidget { // ✅ Use ConsumerStatefulWidget
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> { // ✅ Use ConsumerState
  bool _notificationsEnabled = false;

  @override
  Widget build(BuildContext context) {
    // ✅ Access the theme provider using the ref object
    final themeNotifier = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Settings",
          style: TextStyle(
            fontFamily: 'Glacial',
            color: Colors.white,
          ),
        ),
        backgroundColor: Theme.of(context).primaryColor,
        elevation: 4,
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: Icon(Icons.person, color: Theme.of(context).primaryColor),
              title: Text("Account Settings"),
              subtitle: Text("Manage your profile information"),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.pushNamed(context, '/Profile');
              },
            ),
          ),
          SizedBox(height: 10),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: SwitchListTile(
              secondary: Icon(Icons.notifications, color: Theme.of(context).primaryColor),
              title: Text("Enable Notifications"),
              value: _notificationsEnabled,
              onChanged: (value) {
                setState(() {
                  _notificationsEnabled = value;
                });
              },
            ),
          ),
          SizedBox(height: 10),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: SwitchListTile(
              secondary: Icon(Icons.dark_mode, color: Theme.of(context).primaryColor),
              title: Text("Dark Mode"),
                value: themeNotifier.isDarkMode,
                onChanged: (value) {
                  themeNotifier.toggleTheme(value);
                }
            ),
          ),
          SizedBox(height: 10),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: Icon(Icons.info_outline, color: Theme.of(context).primaryColor),
              title: Text("About App"),
              subtitle: Text("Version 1.0.0"),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'Healthcare Chatbot',
                  applicationVersion: '1.0.0',
                  applicationLegalese: '© 2025 Your Name or Company',
                );
              },
            ),
          ),
          SizedBox(height: 10),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: Icon(Icons.help_outline, color: Theme.of(context).primaryColor),
              title: Text("Help & Feedback"),
              trailing: Icon(Icons.arrow_forward_ios),
              onTap: () {
                // Navigate to help screen if exists
              },
            ),
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}