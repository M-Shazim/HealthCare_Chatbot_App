import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/interaction_provider.dart';
import '../models/interaction_model.dart';
import 'package:intl/intl.dart'; // Add this import for date formatting

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // ✅ Watch the Riverpod provider for real data
    final interactionsAsync = ref.watch(interactionProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Patient History',
          style: TextStyle(
            fontFamily: 'Glacial',
            color: Colors.white,
          ),),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // This line tells Riverpod to re-run the FutureProvider,
              // fetching the latest data from the backend.
              ref.invalidate(interactionProvider);
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // 🔍 Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              style: TextStyle(color: theme.textTheme.bodyLarge?.color),
              decoration: InputDecoration(
                hintText: 'Search past symptoms...',
                hintStyle: TextStyle(color: isDark ? Colors.white60 : Colors.black54),
                prefixIcon: Icon(Icons.search, color: theme.iconTheme.color),
                filled: true,
                fillColor: isDark ? Colors.grey[850] : Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // 📄 Interaction History List
          // ✅ Use .when to handle loading, data, and error states
          Expanded(
            child: interactionsAsync.when(
              data: (interactions) {
                // The mock data had 'recommendation' and 'symptom'.
                // Your new Interaction model has 'symptomInput' and 'aiResponse'.
                // You will also need to format the date.

                if (interactions.isEmpty) {
                  return const Center(child: Text('No history found. Start a conversation with the chatbot!'));
                }

                return ListView.builder(
                  itemCount: interactions.length,
                  itemBuilder: (context, index) {
                    final interaction = interactions[index];
                    // 💡 FIX: Safely format the date using a null check
                    final formattedDate = interaction.timestamp != null
                        ? DateFormat('yyyy-MM-dd HH:mm').format(interaction.timestamp!)
                        : 'N/A';
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Card(
                        color: theme.cardColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 4,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.access_time, size: 18, color: theme.iconTheme.color),
                                  SizedBox(width: 5),
                                  Text(
                                    formattedDate,
                                    style: TextStyle(color: theme.textTheme.bodySmall?.color),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              _label('Symptom:', interaction.symptomInput, theme),
                              _label('Chatbot Response:', interaction.aiResponse, theme),
                              // Your mock data had 'recommendation', which is likely part of 'aiResponse' in your new model.
                              // You may need to parse this if it's a separate field later.
                              // For now, we'll assume it's part of the response.
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(child: Text('Error loading history: $error')),
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Keep your helper function, but update the parameters
  Widget _label(String label, String? value, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: theme.colorScheme.primary,
          ),
        ),
        SizedBox(height: 2),
        Text(
          value ?? '',
          style: TextStyle(
            fontSize: 15,
            color: theme.textTheme.bodyMedium?.color,
          ),
        ),
        SizedBox(height: 8),
      ],
    );
  }
}