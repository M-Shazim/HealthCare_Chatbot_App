// lib/models/interaction_model.dart
class Interaction {
  final int? id;
  final String sender;
  final String symptomInput;
  final String aiResponse;
  final DateTime? timestamp;

  // Fields for the structured AI response
  final String? aiDiagnosis;
  final String? aiSpecialty;
  final String? aiMedication;
  final String? aiConclusion; // ✅ NEW: Conclusion text field
  final bool? hasConclusion;
  final int? chatId;  // ✅ NEW: Chat ID field

  Interaction({
    this.id,
    required this.sender,
    required this.symptomInput,
    required this.aiResponse,
    this.timestamp,
    this.aiDiagnosis,
    this.aiSpecialty,
    this.aiMedication,
    this.aiConclusion,
    this.hasConclusion,
    this.chatId,
  });

  factory Interaction.fromJson(Map<String, dynamic> json) {
    return Interaction(
      id: json['id'],
      sender: 'ai',
      symptomInput: json['symptom_input'] ?? '',
      aiResponse: json['ai_response'],
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp']) : null,
      aiDiagnosis: json['ai_diagnosis'],
      aiSpecialty: json['ai_specialty'],
      aiMedication: json['ai_medication'],
      aiConclusion: json['ai_conclusion'], // ✅ Map the new field
      hasConclusion: json['ai_diagnosis'] != null, // ✅ Determine if a conclusion exists
      chatId: json['chat'],  // ✅ NEW: Map chat ID
    );
  }
}