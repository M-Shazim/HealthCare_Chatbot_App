// lib/models/chat_model.dart
class Chat {
  final int id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String llmProvider;
  final int? interactionCount;

  Chat({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.llmProvider,
    this.interactionCount,
  });

  factory Chat.fromJson(Map<String, dynamic> json) {
    return Chat(
      id: json['id'],
      title: json['title'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      llmProvider: json['llm_provider'] ?? 'gemini',
      interactionCount: json['interaction_count'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'llm_provider': llmProvider,
    };
  }
}
