// lib/models/interaction_model.dart
class Interaction {
  final int id;
  final String symptomInput;
  final String aiResponse;
  final DateTime timestamp;

  Interaction({
    required this.id,
    required this.symptomInput,
    required this.aiResponse,
    required this.timestamp,
  });

  factory Interaction.fromJson(Map<String, dynamic> json) {
    return Interaction(
      id: json['id'],
      symptomInput: json['symptom_input'],
      aiResponse: json['ai_response'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}