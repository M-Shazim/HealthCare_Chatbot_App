import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // ✅ Used for time formatting


class ReminderScreen extends StatefulWidget {
  @override
  _ReminderScreenState createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  final TextEditingController _medicineController = TextEditingController();
  TimeOfDay? _selectedTime;
  String _selectedRepeat = 'Once'; // 🔰 Added: Repeat dropdown option
  List<Map<String, dynamic>> _reminders = []; // 🔰 Store all reminders

  // 🔰 Convert time to AM/PM string
  String _formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat.jm().format(dt);
  }

  // 🔰 Time picker for reminder
  void _pickTime(BuildContext context) async {
    final TimeOfDay? picked =
    await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  // 🔰 Add reminder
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

  // 🔰 Edit reminder (pre-fill fields)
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
      _reminders.removeAt(index); // Remove old reminder before updating
    });
  }

  // 🔰 Delete reminder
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text('Medicine Reminders'),
        backgroundColor: Colors.teal.shade700,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 🔰 Form Card UI
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              color: isDark ? Colors.grey[900] : Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _medicineController,
                      decoration: InputDecoration(
                        labelText: 'Medicine Name',
                        prefixIcon: Icon(Icons.medication_outlined),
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
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                        ElevatedButton.icon(
                          icon: Icon(Icons.access_time),
                          label: Text('Pick Time'),
                          onPressed: () => _pickTime(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal.shade400,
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
                      onChanged: (val) {
                        setState(() => _selectedRepeat = val!);
                      },
                      decoration: InputDecoration(
                        labelText: 'Repeat',
                        prefixIcon: Icon(Icons.repeat),
                      ),
                    ),
                    SizedBox(height: 10),
                    ElevatedButton.icon(
                      onPressed: _addReminder,
                      icon: Icon(Icons.alarm_add),
                      label: Text('Save Reminder'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal.shade600,
                        foregroundColor: Colors.white,
                        minimumSize: Size(double.infinity, 45),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 20),

            // 🔰 Reminder List
            Expanded(
              child: _reminders.isEmpty
                  ? Center(child: Text('No reminders set yet.'))
                  : ListView.builder(
                itemCount: _reminders.length,
                itemBuilder: (context, index) {
                  final r = _reminders[index];
                  final timeParts = r['time'].split(':');
                  final formattedTime = _formatTime(TimeOfDay(
                    hour: int.parse(timeParts[0]),
                    minute: int.parse(timeParts[1]),
                  ));
                  return Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    child: ListTile(
                      leading: Icon(Icons.notifications_active, color: Colors.teal),
                      title: Text(r['medicine']),
                      subtitle: Text('Time: $formattedTime | Repeat: ${r['repeat']}'),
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
