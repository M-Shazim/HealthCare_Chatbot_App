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
      'response': 'Possible cause: stress or dehydration.  ',
          'recommendation': 'Ibuprofen.'
    },
    {
      'timestamp': '2025-06-10 18:50',
      'symptom': 'Stomach pain after eating',
      'response': 'Might be indigestion.' ,
       'recommendation': 'Try taking an antacid and eat light meals.'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Patient History'),
        backgroundColor: Colors.teal.shade700,
        elevation: 0,
      ),
      body: Column(
        children: [
          // 🔍 Search Bar (UI Only)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search past symptoms...',
                prefixIcon: Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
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
                              Icon(Icons.access_time, size: 18, color: Colors.grey[700]),
                              SizedBox(width: 5),
                              Text(entry['timestamp'] ?? '', style: TextStyle(color: Colors.grey[700])),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Symptom:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.teal),
                          ),
                          Text(entry['symptom'] ?? '', style: TextStyle(fontSize: 15)),
                          SizedBox(height: 8),
                          Text(
                            'Chatbot Response:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.teal),
                          ),
                          Text(entry['response'] ?? '', style: TextStyle(fontSize: 15)),
                          Text(
                            'Recommendation:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.teal),
                          ),
                          Text(entry['recommendation'] ?? '', style: TextStyle(fontSize:15)),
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
}
