import 'package:flutter/material.dart';

class AppointmentScreen extends StatelessWidget {
  // 🔹 Mocked symptom-based doctor suggestions
  final List<Map<String, String>> doctorSuggestions = [
    {
      'symptom': 'Fever and Cough',
      'name': 'Dr. Sara Ali',
      'specialization': 'General Physician',
      'location': 'City Clinic, Islamabad',
      'time': '10:00 AM - 2:00 PM',
    },
    {

      'symptom': 'Hepatitis',
      'name': 'Dr. Faisal Khan',
      'specialization': 'Gastroenterologist',
      'location': 'MediCare Hospital, Lahore',
      'time': '1:00 PM - 5:00 PM',
    },
    {
      'symptom': 'Severe Headache',
      'name': 'Dr. Ayesha Siddiq',
      'specialization': 'Neurologist',
      'location': 'NeuroCare Centre, Karachi',
      'time': '11:30 AM - 3:30 PM',
    },
  ];

  void _bookAppointment(BuildContext context, String doctorName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Appointment booked with $doctorName')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Suggested Appointments'),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: doctorSuggestions.length,
        itemBuilder: (context, index) {
          final doc = doctorSuggestions[index];
          return Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            margin: EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'You had: ${doc['symptom']}',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 8),
                  Text(
                    doc['name'] ?? '',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal.shade800),
                  ),
                  SizedBox(height: 4),
                  Text('${doc['specialization']}'),
                  Text('📍 ${doc['location']}'),
                  Text('🕒 ${doc['time']}'),
                  SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () => _bookAppointment(context, doc['name']!),
                    icon: Icon(Icons.calendar_month),
                    label: Text('Book Appointment'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal.shade600,
                      foregroundColor: Colors.white,
                      minimumSize: Size(double.infinity, 40),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
