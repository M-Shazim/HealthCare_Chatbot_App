import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReminderScreen extends StatefulWidget {
  @override
  _ReminderScreenState createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final TextEditingController _medicineController = TextEditingController();
  TimeOfDay? _selectedTime;
  String _selectedRepeat = 'Once';
  List<Map<String, dynamic>> _reminders = [];

  String _formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat.jm().format(dt);
  }

  void _pickTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _addReminder() {
    if (_medicineController.text.isNotEmpty && _selectedTime != null) {
      setState(() {
        _reminders.add({
          'medicine': _medicineController.text,
          'time': '${_selectedTime!.hour}:${_selectedTime!.minute}',
          'repeat': _selectedRepeat,
        });
        _medicineController.clear();
        _selectedTime = null;
        _selectedRepeat = 'Once';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Reminder Added")),
      );
    }
  }

  void _editReminder(int index) {
    final reminder = _reminders[index];
    final parts = reminder['time'].split(':');
    setState(() {
      _medicineController.text = reminder['medicine'];
      _selectedTime = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
      _selectedRepeat = reminder['repeat'];
      _reminders.removeAt(index);
    });
  }

  void _deleteReminder(int index) {
    setState(() {
      _reminders.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Reminder Deleted")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Medicine Reminders',
          style: TextStyle(
            fontFamily: 'Glacial',
            color: Colors.white,
          ),),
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
                      items: ['Once', 'Daily', 'Weekly']
                          .map((value) => DropdownMenuItem(
                        child: Text(value),
                        value: value,
                      ))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedRepeat = val!),
                      dropdownColor: theme.cardColor,
                      decoration: InputDecoration(
                        labelText: 'Repeat',
                        labelStyle: TextStyle(color: theme.textTheme.bodySmall?.color),
                        prefixIcon: Icon(Icons.repeat, color: theme.iconTheme.color),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: theme.dividerColor),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: _addReminder,
                      icon: Icon(Icons.alarm_add),
                      label: Text('Save Reminder'),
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
              child: _reminders.isEmpty
                  ? Center(
                child: Text(
                  'No reminders set yet.',
                  style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                ),
              )
                  : ListView.builder(
                itemCount: _reminders.length,
                itemBuilder: (context, index) {
                  final r = _reminders[index];
                  final timeParts = r['time'].split(':');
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
                        r['medicine'],
                        style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                      ),
                      subtitle: Text(
                        'Time: $formattedTime | Repeat: ${r['repeat']}',
                        style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.orange),
                            onPressed: () => _editReminder(index),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteReminder(index),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
