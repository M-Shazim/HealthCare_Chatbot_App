import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:frontend/models/user_profile.dart';

// ✅ Import Riverpod
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/user_profile_provider.dart';

// ✅ Change to ConsumerStatefulWidget
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

// ✅ Change to ConsumerState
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

    // ✅ Watch the Riverpod provider here using ref
    final userProfileAsync = ref.watch(userProfileProvider);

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
      // ✅ Pass the async data to the drawer
      drawer: _buildDrawer(context, userProfileAsync),
      body: userProfileAsync.when(
        data: (profile) {
          if (profile == null) {
            return const Center(child: Text("Profile not found."));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome section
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
                // ... rest of your UI ...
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
                const SizedBox(height: 24),

                // Today's appointment
                Text("Today's Appointment", style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  color: theme.cardColor,
                  elevation: 4,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.primaryColor,
                      child: const Icon(Icons.local_hospital, color: Colors.white),
                    ),
                    title: Text("Dr. Sarah Khan", style: theme.textTheme.bodyLarge),
                    subtitle: const Text("2:30 PM - Cardiologist"),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  ),
                ),
                const SizedBox(height: 24),

                // Health tips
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

  // A separate method to build the drawer so you can pass it the async data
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
                      // ... rest of your drawer items ...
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