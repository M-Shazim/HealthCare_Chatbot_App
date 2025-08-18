import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/reminder_model.dart';
import '../providers/reminder_provider.dart';
import '../services/reminder_service.dart';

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
  String _selectedRepeat = 'Daily';
  int? _editingReminderId;
  int? _customIntervalMinutes;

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

  Future<void> _saveReminder() async {
    final bool isCustom = _selectedRepeat == 'Custom';
    final bool hasTime = !isCustom && _selectedTime != null;
    final bool hasInterval = isCustom && _customIntervalMinutes != null;

    if (_medicineController.text.isNotEmpty && (hasTime || hasInterval)) {
      String reminderTimeToSend = isCustom
          ? '00:00:00'
          : '${_selectedTime!.hour}:${_selectedTime!.minute}:00';

      final newReminder = Reminder(
        id: _editingReminderId ?? 0,
        medicationName: _medicineController.text,
        dosage: _dosageController.text,
        reminderTime: reminderTimeToSend,
        frequency: _selectedRepeat,
        isActive: true,
        notes: _notesController.text,
        intervalMinutes: isCustom ? _customIntervalMinutes : null,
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

        ref.invalidate(reminderProvider);
        _clearForm();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to save reminder: $e")));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please fill out all required fields."))
      );
    }
  }

  Future<void> _deleteReminder(int id) async {
    final service = ReminderService();
    try {
      await service.deleteReminder(id);
      ref.invalidate(reminderProvider);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reminder Deleted")));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed to delete reminder: $e")));
    }
  }

  void _startEditing(Reminder reminder) {
    setState(() {
      _editingReminderId = reminder.id;
      _medicineController.text = reminder.medicationName;
      _dosageController.text = reminder.dosage;
      _notesController.text = reminder.notes;
      _selectedRepeat = reminder.frequency;
      if (reminder.frequency == 'Custom') {
        _customIntervalMinutes = reminder.intervalMinutes;
      } else {
        final timeParts = reminder.reminderTime.split(':');
        _selectedTime = TimeOfDay(hour: int.parse(timeParts[0]), minute: int.parse(timeParts[1]));
      }
    });
  }

  void _clearForm() {
    setState(() {
      _editingReminderId = null;
      _medicineController.clear();
      _dosageController.clear();
      _notesController.clear();
      _selectedTime = null;
      _selectedRepeat = 'Daily';
      _customIntervalMinutes = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                    // ✅ Conditional rendering for the time picker
                    if (_selectedRepeat != 'Custom')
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
                      items: ['Daily', 'Weekly', 'Once', 'Custom']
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
                    // ✅ Conditional rendering for the custom interval field
                    if (_selectedRepeat == 'Custom')
                      Padding(
                        padding: const EdgeInsets.only(top: 10.0),
                        child: TextField(
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            setState(() {
                              _customIntervalMinutes = int.tryParse(value);
                            });
                          },
                          decoration: InputDecoration(
                            labelText: 'Interval in minutes',
                            hintText: 'e.g., 30 for every 30 minutes',
                            prefixIcon: Icon(Icons.timer_outlined),
                            border: OutlineInputBorder(),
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
                      // Format the display text based on the frequency
                      String subtitleText;
                      if (r.frequency == 'Custom') {
                        subtitleText = 'Repeat: Every ${r.intervalMinutes} minutes';
                      } else {
                        final timeParts = r.reminderTime.split(':');
                        final formattedTime = _formatTime(
                          TimeOfDay(
                            hour: int.parse(timeParts[0]),
                            minute: int.parse(timeParts[1]),
                          ),
                        );
                        subtitleText = 'Time: $formattedTime | Repeat: ${r.frequency}';
                      }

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
                            subtitleText,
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