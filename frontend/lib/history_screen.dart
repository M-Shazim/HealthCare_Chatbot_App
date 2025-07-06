import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  // 🔹 Mocked patient-chatbot interaction history
  final List<Map<String, String>> interactionHistory = [
    {
      'timestamp': '2025-07-01 14:30',
      'symptom': 'Fever and cough',
      'response': 'You may have the flu.',
      'recommendation': 'Paracetamol and rest.'
    },
    {
      'timestamp': '2025-06-25 10:15',
      'symptom': 'Severe headache',
      'response': 'Possible cause: stress or dehydration.',
      'recommendation': 'Ibuprofen.'
    },
    {
      'timestamp': '2025-06-10 18:50',
      'symptom': 'Stomach pain after eating',
      'response': 'Might be indigestion.',
      'recommendation': 'Try taking an antacid and eat light meals.'
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
          Expanded(
            child: ListView.builder(
              itemCount: interactionHistory.length,
              itemBuilder: (context, index) {
                final entry = interactionHistory[index];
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
                                entry['timestamp'] ?? '',
                                style: TextStyle(color: theme.textTheme.bodySmall?.color),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          _label('Symptom:', entry['symptom'], theme),
                          _label('Chatbot Response:', entry['response'], theme),
                          _label('Recommendation:', entry['recommendation'], theme),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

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
