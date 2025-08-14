import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// ✅ Import API config and token service
import '../services/token_service.dart';
import '../config/config.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  // ✅ Updated controllers to match backend attributes
  Map<String, TextEditingController> controllers = {
    'First Name': TextEditingController(),
    'Last Name': TextEditingController(),
    'Username': TextEditingController(),
    'Email': TextEditingController(),
    'Age': TextEditingController(),
    'Phone': TextEditingController(),
    'Location': TextEditingController(),
    'Bio': TextEditingController(),
  };

  String gender = 'Male'; // ✅ Gender dropdown state

  @override
  void initState() {
    super.initState();
    _loadProfileData(); // ✅ Fetch profile data from backend on load
  }

  Future<void> _loadProfileData() async {
    try {
      String? accessToken = await TokenService().getValidAccessToken();
      if (accessToken == null) return;

      final response = await http.get(
        Uri.parse(ApiConfig.profile),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // ✅ Populate controllers with backend data
        setState(() {
          controllers['First Name']!.text = data['first_name'] ?? '';
          controllers['Last Name']!.text = data['last_name'] ?? '';
          controllers['Username']!.text = data['username'] ?? '';
          controllers['Email']!.text = data['email'] ?? '';
          controllers['Age']!.text = data['age']?.toString() ?? '';
          controllers['Phone']!.text = data['phone'] ?? '';
          controllers['Location']!.text = data['location'] ?? '';
          controllers['Bio']!.text = data['bio'] ?? '';
          gender = data['gender'] ?? 'Male';
        });
      } else {
        print('Failed to load profile: ${response.body}');
      }
    } catch (e) {
      print('Error fetching profile: $e');
    }
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _profileImage = File(picked.path);
      });
    }
  }

  Future<void> _fetchLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        await Geolocator.openLocationSettings();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Location permission denied')),
          );
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude, position.longitude);
      Placemark place = placemarks.first;

      setState(() {
        controllers['Location']!.text =
        '${place.locality}, ${place.country}';
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to get location: $e')),
      );
    }
  }

  void _showEditDialog(String label) {
    final controller = controllers[label]!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Edit $label',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Glacial')),
            SizedBox(height: 10),
            if (label == 'Location')
              ElevatedButton.icon(
                icon: Icon(Icons.location_searching),
                label: Text('Fetch Current Location'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  await _fetchLocation();
                  Navigator.pop(context);
                },
              )
            else
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  labelText: label,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            SizedBox(height: 12),
            if (label != 'Location')
              ElevatedButton(
                onPressed: () {
                  setState(() {});
                  Navigator.pop(context);
                },
                child: Text('Save', style: TextStyle(fontFamily: 'Glacial')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileField(String label, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.symmetric(vertical: 6),
      padding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          if (!isDark)
            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).primaryColor),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 14,
                        color:
                        Theme.of(context).textTheme.bodySmall!.color,
                        fontFamily: 'Glacial')),
                Text(controllers[label]?.text ?? '',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        fontFamily: 'Glacial')),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit,
                color: isDark ? Colors.grey[300] : Colors.grey[700]),
            onPressed: () => _showEditDialog(label),
          ),
        ],
      ),
    );
  }

  void _saveProfile() async {
    try {
      String? accessToken = await TokenService().getValidAccessToken();
      if (accessToken == null) return;

      final body = {
        "first_name": controllers['First Name']!.text,
        "last_name": controllers['Last Name']!.text,
        "username": controllers['Username']!.text,
        "email": controllers['Email']!.text,
        "age": controllers['Age']!.text,
        "phone": controllers['Phone']!.text,
        "location": controllers['Location']!.text,
        "bio": controllers['Bio']!.text,
        "gender": gender,
      };

      final response = await http.patch(
        Uri.parse(ApiConfig.profile),
        headers: {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'application/json',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Profile saved successfully!'),
            backgroundColor: Theme.of(context).primaryColor,
          ),
        );
      } else {
        print('Failed to save profile: ${response.body}');
      }
    } catch (e) {
      print('Error saving profile: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // ✅ Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(top: 60, bottom: 30),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [Colors.teal.shade800, Colors.teal.shade600]
                    : [Color(0xFFB4DBDC), Color(0xFF81C5C6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius:
              BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 55,
                      backgroundImage: _profileImage != null
                          ? FileImage(_profileImage!)
                          : AssetImage('assets/pp.jpg') as ImageProvider,
                    ),
                    GestureDetector(
                      onTap: _pickImage,
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        radius: 18,
                        child: Icon(Icons.camera_alt,
                            size: 18,
                            color: Theme.of(context).primaryColor),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Text(
                  '${controllers['First Name']!.text} ${controllers['Last Name']!.text}',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Glacial',
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  controllers['Email']!.text,
                  style: TextStyle(
                      color: isDark
                          ? Colors.white70
                          : Colors.teal.shade900,
                      fontFamily: 'Glacial',
                      fontSize: 14),
                ),
              ],
            ),
          ),

          // ✅ Fields
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  _buildProfileField('First Name', Icons.person),
                  _buildProfileField('Last Name', Icons.person_outline),
                  _buildProfileField('Username', Icons.alternate_email),
                  _buildProfileField('Email', Icons.email),
                  _buildProfileField('Age', Icons.cake),

                  // ✅ Gender Dropdown
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 6),
                    padding: EdgeInsets.symmetric(
                        vertical: 14, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.male,
                            color: Theme.of(context).primaryColor),
                        SizedBox(width: 14),
                        Expanded(
                          child: DropdownButton<String>(
                            value: gender,
                            isExpanded: true,
                            items: ['Male', 'Female', 'Other']
                                .map((g) => DropdownMenuItem(
                              value: g,
                              child: Text(g),
                            ))
                                .toList(),
                            onChanged: (value) {
                              setState(() => gender = value!);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),

                  _buildProfileField('Phone', Icons.phone),
                  _buildProfileField('Location', Icons.location_on),
                  _buildProfileField('Bio', Icons.info_outline),

                  SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _saveProfile,
                    icon: Icon(Icons.save),
                    label: Text('Save Profile'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                      textStyle: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Glacial',
                      ),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
