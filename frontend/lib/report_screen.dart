import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ReportScreen extends StatefulWidget {
  @override
  _ReportScreenState createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final TextEditingController _nameController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  String _reportType = 'Summary';

  bool _showReport = false;

  Future<void> _pickDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? (_startDate ?? DateTime.now()) : (_endDate ?? DateTime.now()),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _generateReport() {
    if (_nameController.text.isNotEmpty && _startDate != null && _endDate != null) {
      setState(() => _showReport = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all fields.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('yyyy-MM-dd');

    return Scaffold(
      appBar: AppBar(
        title: Text('Generate Report'),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // 📝 Form Inputs
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: 'Patient Name',
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton.icon(
                            icon: Icon(Icons.date_range),
                            label: Text(_startDate == null
                                ? 'Start Date'
                                : 'From: ${formatter.format(_startDate!)}'),
                            onPressed: () => _pickDate(context, true),
                          ),
                        ),
                        Expanded(
                          child: TextButton.icon(
                            icon: Icon(Icons.date_range),
                            label: Text(_endDate == null
                                ? 'End Date'
                                : 'To: ${formatter.format(_endDate!)}'),
                            onPressed: () => _pickDate(context, false),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _reportType,
                      items: ['Summary', 'Full History', 'Prescriptions Only']
                          .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                          .toList(),
                      onChanged: (value) => setState(() => _reportType = value!),
                      decoration: InputDecoration(
                        labelText: 'Report Type',
                        prefixIcon: Icon(Icons.assignment),
                      ),
                    ),
                    SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: _generateReport,
                      icon: Icon(Icons.download),
                      label: Text('Generate Report'),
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

            // 📄 Mock Report
            if (_showReport)
              Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("🩺 Health Report", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      Text("Name: ${_nameController.text}"),
                      Text("Period: ${formatter.format(_startDate!)} to ${formatter.format(_endDate!)}"),
                      Text("Type: $_reportType"),
                      SizedBox(height: 12),
                      Divider(),
                      Text("Sample Details:\n- Fever on 1 July\n- Medication: Paracetamol\n- Outcome: Recovered"),
                      SizedBox(height: 20),
                      OutlinedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Downloading report (mock)...')),
                          );
                        },
                        icon: Icon(Icons.file_download),
                        label: Text("Download PDF"),
                      )
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
