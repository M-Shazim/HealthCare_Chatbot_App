import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme_provider.dart';
import 'services/preferences_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = false;
  String _selectedLLM = 'gemini';

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final llmProvider = PreferencesService.getDefaultLLMProvider();
    setState(() {
      _selectedLLM = llmProvider;
    });
  }

  Future<void> _saveLLMPreference(String provider) async {
    await PreferencesService.setDefaultLLMProvider(provider);
    setState(() {
      _selectedLLM = provider;
    });
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Default AI model updated to ${provider == 'gemini' ? 'Gemini' : 'OpenBioLLM'}'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
          
          // ✅ NEW: LLM Provider Selection
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: Icon(Icons.psychology, color: Theme.of(context).primaryColor),
              title: Text("AI Model"),
              subtitle: Text(_selectedLLM == 'gemini' ? 'Gemini (Fast & General)' : 'OpenBioLLM (Medical Specialist)'),
              trailing: DropdownButton<String>(
                value: _selectedLLM,
                underline: SizedBox(),
                items: [
                  DropdownMenuItem(
                    value: 'gemini',
                    child: Row(
                      children: [
                        Icon(Icons.flash_on, size: 18),
                        SizedBox(width: 8),
                        Text('Gemini'),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'custom',
                    child: Row(
                      children: [
                        Icon(Icons.medical_services, size: 18),
                        SizedBox(width: 8),
                        Text('OpenBioLLM'),
                      ],
                    ),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    _saveLLMPreference(value);
                  }
                },
              ),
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