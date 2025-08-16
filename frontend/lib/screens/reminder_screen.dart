import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/reminder_model.dart';
import '../providers/reminder_provider.dart'; // We'll create this in a moment
import '../services/reminder_service.dart'; // Already created

// 🎯 Changed to ConsumerWidget for Riverpod integration
class ReminderScreen extends ConsumerStatefulWidget {
  const ReminderScreen({super.key});

  @override
  ConsumerState<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends ConsumerState<ReminderScreen> {
  final TextEditingController _medicineController = TextEditingController();
  final TextEditingController _dosageController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  TimeOfDay? _selectedTime;
  String _selectedRepeat = 'Daily'; // Match with backend model's default

  // 🔹 State for the form (Add/Edit)
  int? _editingReminderId;

  String _formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat.jm().format(dt);
  }

  void _pickTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  // ✅ New method to handle saving reminders to the backend
  Future<void> _saveReminder() async {
    if (_medicineController.text.isNotEmpty && _selectedTime != null) {
      final newReminder = Reminder(
        id: 0, // ID is assigned by the backend
        medicationName: _medicineController.text,
        dosage: _dosageController.text,
        reminderTime: '${_selectedTime!.hour}:${_selectedTime!.minute}:00', // Format for Django's TimeField
        frequency: _selectedRepeat,
        isActive: true,
        notes: _notesController.text,
      );

      final service = ReminderService();
      try {
        if (_editingReminderId != null) {
          await service.updateReminder(_editingReminderId!, newReminder);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reminder Updated")));
        } else {
          await service.createReminder(newReminder);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reminder Added")));
        }

        // 🚀 Invalidate the provider to fetch the latest data
        ref.invalidate(reminderProvider);

        // Clear the form
        _clearForm();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to save reminder: $e")));
      }
    }
  }

  // ✅ New method to delete a reminder from the backend
  Future<void> _deleteReminder(int id) async {
    final service = ReminderService();
    try {
      await service.deleteReminder(id);
      // 🚀 Invalidate the provider to fetch the latest data
      ref.invalidate(reminderProvider);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reminder Deleted")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to delete reminder: $e")));
    }
  }

  // ✅ Method to populate the form for editing
  void _startEditing(Reminder reminder) {
    setState(() {
      _editingReminderId = reminder.id;
      _medicineController.text = reminder.medicationName;
      _dosageController.text = reminder.dosage;
      _notesController.text = reminder.notes;
      final timeParts = reminder.reminderTime.split(':');
      _selectedTime = TimeOfDay(hour: int.parse(timeParts[0]), minute: int.parse(timeParts[1]));
      _selectedRepeat = reminder.frequency;
    });
  }

  // ✅ New helper method to clear the form
  void _clearForm() {
    setState(() {
      _editingReminderId = null;
      _medicineController.clear();
      _dosageController.clear();
      _notesController.clear();
      _selectedTime = null;
      _selectedRepeat = 'Daily';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // ✅ Watch the Riverpod provider to get the reminders
    final remindersAsync = ref.watch(reminderProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Medicine Reminders',
          style: TextStyle(
            fontFamily: 'Glacial',
            color: Colors.white,
          ),
        ),
        backgroundColor: theme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 🔰 Reminder Form
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              color: theme.cardColor,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _medicineController,
                      style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                      decoration: InputDecoration(
                        labelText: 'Medicine Name',
                        prefixIcon: Icon(Icons.medication_outlined, color: theme.iconTheme.color),
                        labelStyle: TextStyle(color: theme.textTheme.bodySmall?.color),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: theme.dividerColor),
                        ),
                      ),
                    ),
                    TextField(
                      controller: _dosageController,
                      style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                      decoration: InputDecoration(
                        labelText: 'Dosage (e.g., 5mg)',
                        prefixIcon: Icon(Icons.medication_outlined, color: theme.iconTheme.color),
                        labelStyle: TextStyle(color: theme.textTheme.bodySmall?.color),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: theme.dividerColor),
                        ),
                      ),
                    ),
                    TextField(
                      controller: _notesController,
                      style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                      decoration: InputDecoration(
                        labelText: 'Notes',
                        prefixIcon: Icon(Icons.notes, color: theme.iconTheme.color),
                        labelStyle: TextStyle(color: theme.textTheme.bodySmall?.color),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: theme.dividerColor),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedTime == null
                                ? 'No time selected'
                                : 'Time: ${_formatTime(_selectedTime!)}',
                            style: TextStyle(
                              fontSize: 16,
                              color: theme.textTheme.bodyMedium?.color,
                            ),
                          ),
                        ),
                        ElevatedButton.icon(
                          icon: Icon(Icons.access_time),
                          label: Text('Pick Time'),
                          onPressed: () => _pickTime(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _selectedRepeat,
                      items: ['Daily', 'Weekly', 'Once']
                          .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      ))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedRepeat = val!),
                      dropdownColor: theme.cardColor,
                      decoration: InputDecoration(
                        labelText: 'Frequency',
                        labelStyle: TextStyle(color: theme.textTheme.bodySmall?.color),
                        prefixIcon: Icon(Icons.repeat, color: theme.iconTheme.color),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: theme.dividerColor),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: _saveReminder,
                      icon: Icon(_editingReminderId == null ? Icons.alarm_add : Icons.save),
                      label: Text(_editingReminderId == null ? 'Save Reminder' : 'Update Reminder'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        minimumSize: Size(double.infinity, 45),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // 🔰 Reminders List
            Expanded(
              child: remindersAsync.when(
                data: (reminders) {
                  if (reminders.isEmpty) {
                    return Center(
                      child: Text(
                        'No reminders set yet.',
                        style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: reminders.length,
                    itemBuilder: (context, index) {
                      final r = reminders[index];
                      final timeParts = r.reminderTime.split(':');
                      final formattedTime = _formatTime(
                        TimeOfDay(
                          hour: int.parse(timeParts[0]),
                          minute: int.parse(timeParts[1]),
                        ),
                      );
                      return Card(
                        elevation: 4,
                        color: theme.cardColor,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        child: ListTile(
                          leading: Icon(Icons.notifications_active,
                              color: theme.colorScheme.primary),
                          title: Text(
                            r.medicationName,
                            style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                          ),
                          subtitle: Text(
                            'Time: $formattedTime | Repeat: ${r.frequency}',
                            style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit, color: Colors.orange),
                                onPressed: () => _startEditing(r),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteReminder(r.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(child: Text('Error: $error')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}