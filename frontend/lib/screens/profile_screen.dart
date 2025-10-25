import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// ✅ Import API config and services
import '../../services/token_service.dart';
import '../../services/user_profile_service.dart';
import '../../config/config.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/user_profile.dart';
import '../../utils/snackbar_helper.dart';
import '../providers/user_profile_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey<ScaffoldMessengerState>();
  final profileService = UserProfileService();

  Future<bool> hasInternetConnection() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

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

  String gender = 'Male';

  @override
  void initState() {
    super.initState();
    // Only call the data loading method once here.
    _loadProfileData();
  }

  // Dispose controllers to prevent memory leaks.
  @override
  void dispose() {
    controllers.forEach((key, controller) => controller.dispose());
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    try {
      final hasInternet = await hasInternetConnection();
      final localProfile = await profileService.getProfile();

      if (localProfile != null && !hasInternet) {
        _populateControllers(localProfile.toJson());
        showCustomSnackBar(
          context,
          "Showing saved profile (offline mode)",
          backgroundColor: const Color(0xFF00687A),
        );
        return;
      }

      if (!hasInternet) {
        return;
      }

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
        _populateControllers(data);
        await profileService.saveProfile(UserProfile.fromJson(data));
      }
    } catch (e) {
      print('Error fetching profile: $e');
    }
  }

  void _populateControllers(Map<String, dynamic> profileData) {
    if (!mounted) return;

    setState(() {
      // 🩵 FIX: use safe null fallback for all
      controllers['First Name']!.text = (profileData['first_name'] ?? '').toString();
      controllers['Last Name']!.text = (profileData['last_name'] ?? '').toString();
      controllers['Username']!.text = (profileData['username'] ?? '').toString();
      controllers['Email']!.text = (profileData['email'] ?? '').toString();
      controllers['Age']!.text = (profileData['age']?.toString() ?? '');
      controllers['Phone']!.text = (profileData['phone'] ?? '').toString();
      controllers['Location']!.text = (profileData['location'] ?? '').toString();
      controllers['Bio']!.text = (profileData['bio'] ?? '').toString();

      // 🩵 FIX: ensure gender is valid
      final validGenders = ['Male', 'Female', 'Other'];
      final fetchedGender = (profileData['gender'] ?? '').toString();
      gender = validGenders.contains(fetchedGender) ? fetchedGender : 'Male';
    });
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
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
          showCustomSnackBar(
            context,
            "Location permission denied",
            backgroundColor: Colors.red,
          );
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
      Placemark place = placemarks.first;

      // ✅ Combine multiple fields for a more specific location
      String specificLocation = '';


      //Commented out, because in case of lower towns or villages, the results may vary.
      // Start with the smallest known unit (subLocality/town)
      // if (place.subLocality != null && place.subLocality!.isNotEmpty) {
      //   specificLocation += '${place.subLocality}, ';
      // }
      //
      // // Add the city (locality)
      // if (place.locality != null && place.locality!.isNotEmpty) {
      //   specificLocation += '${place.locality}, ';
      // }

      // Add the city (subadministrativeArea)
      if (place.subAdministrativeArea != null && place.subAdministrativeArea!.isNotEmpty) {
        specificLocation += '${place.subAdministrativeArea}, ';
      }

      // Add the province (administrativeArea)
      if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
        specificLocation += '${place.administrativeArea}, ';
      }

      // Add the country
      if (place.country != null && place.country!.isNotEmpty) {
        specificLocation += '${place.country}';
      }
      // if (place.subAdministrativeArea != null && place.subAdministrativeArea!.isNotEmpty) {
      //   specificLocation = '${place.subAdministrativeArea}, ${place.administrativeArea}, ${place.country}';
      // } else {
      //   specificLocation = '${place.locality}, ${place.administrativeArea}, ${place.country}';
      // }
      print(specificLocation);
      // Clean up any trailing commas and spaces
      specificLocation = specificLocation.trim().replaceAll(RegExp(r',\s*$'), '');
      print(specificLocation);

      setState(() {
        controllers['Location']!.text = specificLocation;
      });
    } catch (e) {
      showCustomSnackBar(
        context,
        "Failed to get location: $e",
        backgroundColor: Colors.red,
      );
    }
  }

  void _showEditDialog(String label) {
    final controller = controllers[label]!;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Edit $label', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Glacial')),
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
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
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
          if (!isDark) BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))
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
                Text(label, style: TextStyle(fontSize: 14, color: Theme.of(context).textTheme.bodySmall!.color, fontFamily: 'Glacial')),
                Text(controllers[label]?.text ?? '', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, fontFamily: 'Glacial')),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit, color: isDark ? Colors.grey[300] : Colors.grey[700]),
            onPressed: () => _showEditDialog(label),
          ),
        ],
      ),
    );
  }

  void _saveProfile() async {
    print("Save button pressed");
    try {
      String? accessToken = await TokenService().getValidAccessToken();
      if (accessToken == null) return;

      final body = {
        "first_name": controllers['First Name']!.text,
        "last_name": controllers['Last Name']!.text,
        "username": controllers['Username']!.text,
        "email": controllers['Email']!.text,
        "age": int.tryParse(controllers['Age']!.text) ?? 0,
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
      if (response.statusCode == 200 || response.statusCode == 204) {
        final localProfile = await profileService.getProfile();
        print(localProfile?.id);

        final updatedProfile = UserProfile(
          id: localProfile?.id ?? 0,
          username: controllers['Username']!.text,
          email: controllers['Email']!.text,
          firstName: controllers['First Name']!.text,
          lastName: controllers['Last Name']!.text,
          bio: controllers['Bio']!.text,
          age: int.tryParse(controllers['Age']!.text),
          gender: gender,
          phone: controllers['Phone']!.text,
          location: controllers['Location']!.text,
        );

        await profileService.saveProfile(updatedProfile);

        // ✅ THIS IS THE MISSING LINE
        // Invalidate the provider to trigger a re-fetch in any listening widgets
        ref.invalidate(userProfileProvider);

        if (mounted) {
          showCustomSnackBar(
            context,
            "Profile saved successfully!",
            backgroundColor: const Color(0xFF00687A),
          );
        }
      } else {
        print('Failed to save profile: ${response.body}');
        showCustomSnackBar(
          context,
          "Failed to save profile!",
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      print('Error saving profile: $e');
      showCustomSnackBar(
        context,
        "Error saving profile!",
        backgroundColor: Colors.red,
      );
    }
  }
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final profileAsync = ref.watch(userProfileProvider);
    final genderOptions = ['Male', 'Female', 'Other'];


    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: profileAsync.when(
        data: (profile) {
          if (profile == null) {
            return Center(child: Text("No profile found"));
          }

          // ✅ Wrap everything in a CustomScrollView for the collapsing effect
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 250.0,
                // floating: false,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    '', // keep title empty since you're using custom layout below
                    style: TextStyle(
                      fontFamily: 'Glacial',
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  centerTitle: true,
                  background: Container(
                    padding: const EdgeInsets.only(top: 60, bottom: 30),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? [Colors.teal.shade800, Colors.teal.shade600]
                            : [const Color(0xFFB4DBDC), const Color(0xFF81C5C6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),

                        // 🩵 Profile Image
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            CircleAvatar(
                              radius: 55,
                              backgroundImage: _profileImage != null
                                  ? FileImage(_profileImage!)
                                  : const AssetImage('assets/pp.jpg') as ImageProvider,
                            ),
                            GestureDetector(
                              onTap: _pickImage,
                              child: CircleAvatar(
                                backgroundColor: Colors.white,
                                radius: 18,
                                child: Icon(
                                  Icons.camera_alt,
                                  size: 18,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // 🩵 Safe display name with fallbacks
                        Text(
                          (() {
                            final first = controllers['First Name']?.text.trim() ?? '';
                            final last = controllers['Last Name']?.text.trim() ?? '';
                            final username = controllers['Username']?.text.trim() ?? '';
                            if (first.isNotEmpty || last.isNotEmpty) {
                              return '$first $last';
                            } else if (username.isNotEmpty) {
                              return username;
                            } else {
                              return 'User';
                            }
                          })(),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Glacial',
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),

                        const SizedBox(height: 4),

                        // 🩵 Safe email display with fallback
                        Text(
                          (controllers['Email']?.text.trim().isNotEmpty ?? false)
                              ? controllers['Email']!.text.trim()
                              : 'No email provided',
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.teal.shade900,
                            fontFamily: 'Glacial',
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              ),
              // ✅ Wrap the rest of your content in a SliverToBoxAdapter
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ListView(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    children: [
                      _buildProfileField('First Name', Icons.person),
                      _buildProfileField('Last Name', Icons.person_outline),
                      _buildProfileField('Username', Icons.alternate_email),
                      // ... (the rest of your _buildProfileField calls and widgets)
                      _buildProfileField('Email', Icons.email),
                      _buildProfileField('Age', Icons.cake),
                      Container(
                        margin: EdgeInsets.symmetric(vertical: 6),
                        padding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.male, color: Theme.of(context).primaryColor),
                            SizedBox(width: 14),

                            Expanded(
                              // 🩵 FIX: Prevent null/invalid gender crash

                              child: DropdownButton<String>(
                                value: genderOptions.contains(gender) ? gender : null,
                                isExpanded: true,
                                hint: const Text("Select Gender"), // show hint if no valid gender
                                items: genderOptions
                                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                                    .toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setState(() => gender = value);
                                  }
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
                          textStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Glacial'),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
        loading: () => Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text("Error: $err")),
      ),
    );
  }
}