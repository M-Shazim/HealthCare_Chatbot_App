import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/reminder_model.dart';
import '../services/reminder_service.dart';

final reminderProvider = FutureProvider<List<Reminder>>((ref) async {
  final service = ReminderService();
  return service.fetchReminders();
});