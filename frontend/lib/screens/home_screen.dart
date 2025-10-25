// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:frontend/models/user_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/user_profile_provider.dart';
import '../providers/search_history_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/config.dart';


class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String getGreetingName(UserProfile profile) {
    if (profile.username.isNotEmpty) {
      return profile.username;
    } else if (profile.firstName != null && profile.firstName!.isNotEmpty) {
      return profile.firstName!;
    } else if (profile.lastName != null && profile.lastName!.isNotEmpty) {
      return profile.lastName!;
    } else {
      return "User";
    }
  }

  void _onDrawerItemTap(String routeName) async {
    Navigator.pop(context);

    if (routeName == '/login') {
      // 🔹 Perform logout
      try {
        final storage = FlutterSecureStorage();
        final refreshToken = await storage.read(key: 'refresh');

        if (refreshToken != null) {
          final response = await http.post(
            Uri.parse(ApiConfig.logout),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'refresh': refreshToken}),
          );

          // optional: check backend response
          if (response.statusCode == 205 || response.statusCode == 200) {
            print('Logout success');
          } else {
            print('Logout API failed: ${response.body}');
          }
        }

        // 🔹 Remove stored tokens (access + refresh)
        await storage.delete(key: 'access');
        await storage.delete(key: 'refresh');

        // 🔹 Navigate to login page and clear navigation history
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      } catch (e) {
        print('Logout error: $e');
      }

      return;
    }

    // For all other routes
    if (routeName.startsWith('/')) {
      Navigator.pushNamed(context, routeName);
    }
  }


  Widget _buildQuickActionCard(String? lastSearch) {
    final theme = Theme.of(context);
    final title = lastSearch != null ? "Your Last Search" : "Find a Doctor";
    final subtitle = lastSearch != null ? "Tap to search for a $lastSearch" : "Start your health journey now!";
    final icon = lastSearch != null ? Icons.search : Icons.medical_services_outlined;
    final route = '/Appointments';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 6,
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, route, arguments: lastSearch);
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: theme.primaryColor,
                child: Icon(icon, color: Colors.white, size: 28),
                radius: 30,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: theme.primaryColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final userProfileAsync = ref.watch(userProfileProvider);
    final searchHistoryAsync = ref.watch(searchHistoryProvider);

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
        title: const Text(
          'HealthTalk',
          style: TextStyle(
            fontFamily: 'Glacial',
            color: Colors.white,
          ),
        ),
      ),
      drawer: _buildDrawer(context, userProfileAsync),
      body: userProfileAsync.when(
        data: (profile) {
          if (profile == null) {
            return const Center(child: Text("Profile not found."));
          }

          final lastSearch = searchHistoryAsync.value?.firstOrNull;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hello, ${getGreetingName(profile)} 👋",
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Glacial'),
                ),
                const SizedBox(height: 6),
                Text(
                  "How can we help you today?",
                  style: TextStyle(fontSize: 16, color: theme.textTheme.bodyMedium!.color),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _actionCard(Icons.chat_bubble, "Chat", '/Chatbot'),
                    _actionCard(Icons.notifications, "Reminders", '/Reminder'),
                    _actionCard(Icons.history, "History", '/History'),
                    _actionCard(Icons.person, "Profile", '/Profile'),
                  ],
                ),
                const SizedBox(height: 24),

                Text("Your Health Summary", style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                _buildQuickActionCard(lastSearch),

                const SizedBox(height: 24),

                Text("Recent Searches", style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),

                // ✅ This section is optimized
                searchHistoryAsync.when(
                  data: (history) {
                    final displayHistory = history.where((s) => s != lastSearch).toList();
                    if (displayHistory.isEmpty && lastSearch == null) {
                      return const Center(child: Text('Start a new search to see your history.'));
                    } else if (displayHistory.isEmpty) {
                      return const Center(child: Text('No other recent searches.'));
                    }
                    return SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: displayHistory.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ActionChip(
                              label: Text(displayHistory[index]),
                              backgroundColor: Colors.blue.shade50,
                              labelStyle: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.bold),
                              onPressed: () {
                                Navigator.pushNamed(context, '/Appointments', arguments: displayHistory[index]);
                              },
                            ),
                          );
                        },
                      ),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => const Center(child: Text('Failed to load history.')),
                ),

                const SizedBox(height: 24),

                Text("Health Tips", style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 3,
                  color: isDark ? Colors.teal.shade900 : Colors.teal.shade50,
                  child: const Padding(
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
                const SizedBox(height: 8),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 3,
                  color: isDark ? Colors.teal.shade900 : Colors.teal.shade50,
                  child: const Padding(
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
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, AsyncValue<UserProfile?> userProfileAsync) {
    return Drawer(
      backgroundColor: Colors.transparent,
      child: Stack(
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor.withOpacity(0.85),
                borderRadius: const BorderRadius.only(topRight: Radius.circular(16), bottomRight: Radius.circular(16)),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: userProfileAsync.when(
                data: (profile) {
                  return ListView(
                    children: [
                      _buildDrawerHeader(profile),
                      _drawerItem(Icons.home, 'Home', 'Home'),
                      _drawerItem(Icons.person, 'Profile', '/Profile'),
                      _drawerItem(Icons.smart_toy, 'Chatbot', '/Chatbot'),
                      _drawerItem(Icons.medical_services, 'Suggested Medication', '/Suggested_Medication'),
                      _drawerItem(Icons.notifications, 'Reminder', '/Reminder'),
                      _drawerItem(Icons.history, 'Patient History', '/History'),
                      _drawerItem(Icons.insert_drive_file, 'Report', '/Report_generation'),
                      _drawerItem(Icons.calendar_today, 'Appointments', '/Appointments'),
                      _drawerItem(Icons.settings, 'Settings', '/Settings'),
                      const Divider(),
                      _drawerItem(Icons.logout, 'Logout', '/login'),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => const Center(child: Text('Error')),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerHeader(UserProfile? profile) {
    final theme = Theme.of(context);
    final greetingName = profile != null ? getGreetingName(profile) : 'User';
    return DrawerHeader(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: theme.primaryColor,
            child: const Icon(Icons.person, size: 36, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Text(
            'Welcome, $greetingName!',
            style: TextStyle(
              fontFamily: 'Glacial',
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: theme.primaryColor,
            ),
          ),
          const SizedBox(height: 4),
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

  Widget _actionCard(IconData icon, String label, String route) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        width: 80,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: Theme.of(context).primaryColor),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}