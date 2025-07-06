import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  File? _profileImage;

  final ImagePicker _picker = ImagePicker();

  // Text controllers
  final TextEditingController _nameController = TextEditingController(text: 'Name here ');
  final TextEditingController _emailController = TextEditingController(text: 'Email here ');
  final TextEditingController _usernameController = TextEditingController(text: 'Username here' );
  final TextEditingController _ageController = TextEditingController(text: 'Your age');
  final TextEditingController _genderController = TextEditingController(text: 'Your gender');
  final TextEditingController _phoneController = TextEditingController(text: 'Your contact');
  final TextEditingController _locationController = TextEditingController(text: 'Set location');

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _profileImage = File(picked.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text('My Profile'),
        backgroundColor: Colors.teal.shade700,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.check : Icons.edit),
            onPressed: () {
              setState(() {
                _isEditing = !_isEditing;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(_isEditing ? 'Edit mode enabled' : 'Changes saved')),
                );
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: Colors.teal.shade400,
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundImage: _profileImage != null
                            ? FileImage(_profileImage!) as ImageProvider
                            : AssetImage('assets/pp.jpg'),
                      ),
                      GestureDetector(
                        onTap: _isEditing ? _pickImage : null,
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 18,
                          child: Icon(Icons.edit, size: 18, color: Colors.teal),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 9),
                  Text(
                    _nameController.text,
                    style: TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 4),
                  Text(
                    _emailController.text,
                    style: TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildEditableCard(Icons.person, 'Username', _usernameController),
                  _buildEditableCard(Icons.email, 'Email', _emailController),
                  _buildEditableCard(Icons.cake, 'Age', _ageController),
                  _buildEditableCard(Icons.male, 'Gender', _genderController),
                  _buildEditableCard(Icons.phone, 'Phone', _phoneController),
                  _buildEditableCard(Icons.location_on, 'Location', _locationController),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditableCard(IconData icon, String label, TextEditingController controller) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 3,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.teal.shade100,
          child: Icon(icon, color: Colors.teal.shade700),
        ),
        title: Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: _isEditing
            ? TextFormField(
          controller: controller,
          decoration: InputDecoration(
            hintText: 'Enter $label',
            border: InputBorder.none,
            isDense: true,
          ),
          onChanged: (value) {
            if (label == 'Username') setState(() {}); // Update name in header
            if (label == 'Email') setState(() {});
          },
        )
            : Text(controller.text),
      ),
    );
  }
}
