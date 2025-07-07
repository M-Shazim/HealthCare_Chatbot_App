import 'package:flutter/material.dart';

class SuggestedMedicationScreen extends StatelessWidget {
  final List<Map<String, String>> _suggestions = [
    {
      'condition': 'Fever',
      'medication': 'Paracetamol',
      'dosage': '500mg every 6 hours',
    },
    {
      'condition': 'Cough',
      'medication': 'Benadryl',
      'dosage': '10ml twice a day',
    },
    {
      'condition': 'Headache',
      'medication': 'Ibuprofen',
      'dosage': '400mg every 8 hours',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Suggested Medication'),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: _suggestions.length,
        itemBuilder: (context, index) {
          final suggestion = _suggestions[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: Icon(Icons.medication_liquid, color: Colors.teal),
                title: Text(suggestion['condition'] ?? '', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Medication: ${suggestion['medication']}'),
                    Text('Dosage: ${suggestion['dosage']}'),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
