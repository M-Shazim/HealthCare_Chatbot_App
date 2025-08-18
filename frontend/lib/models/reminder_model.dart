class Reminder {
  final int id;
  final String medicationName;
  final String dosage;
  final String reminderTime;
  final String frequency;
  final bool isActive;
  final String notes;
  final int? intervalMinutes;

  Reminder({
    required this.id,
    required this.medicationName,
    required this.dosage,
    required this.reminderTime,
    required this.frequency,
    required this.isActive,
    required this.notes,
    this.intervalMinutes,
  });

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'],
      medicationName: json['medication_name'],
      dosage: json['dosage'] ?? '',
      reminderTime: json['reminder_time'],
      frequency: json['frequency'] ?? 'Daily',
      isActive: json['is_active'],
      notes: json['notes'] ?? '',
      intervalMinutes: json['interval_minutes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'medication_name': medicationName,
      'dosage': dosage,
      'reminder_time': reminderTime,
      'frequency': frequency,
      'is_active': isActive,
      'notes': notes,
      'interval_minutes': intervalMinutes,
    };
  }
}