import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/config.dart';
import '../services/token_service.dart';
import '../models/user_profile.dart';
import '../services/user_profile_service.dart';

import '../utils/snackbar_helper.dart';

import 'package:firebase_messaging/firebase_messaging.dart';
import '../services/firebase_messaging_service.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final tokenService = TokenService();
  final profileService = UserProfileService();
  bool _obscurePassword = true;
  bool _isLoading = false;

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();


  Future<void> _submitLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true); // ✅ Added: Start loading

      try {
        // ✅ Added: API URL from .env file
        final String apiUrl = ApiConfig.login;

        print(jsonEncode({
          "username_or_email": _usernameController.text.trim(),
          "password": _passwordController.text.trim(),
        }));


        // ✅ Added: HTTP POST request
        final response = await http.post(
          Uri.parse(apiUrl),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "username_or_email": _usernameController.text.trim(),
            "password": _passwordController.text.trim(),
          }),
        );

        print(response.statusCode);
        print(response.body);


        // ✅ Added: Handle API response
        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);

          if (data["access"] != null && data["refresh"] != null) {
            // ✅ Save tokens
            await tokenService.saveTokens(
              access: data["access"],
              refresh: data["refresh"],
            );

            final firebaseService = FirebaseMessagingService();
            // await firebaseService.initNotifications();
            firebaseService.initNotifications();

            // Save user profile for offline use
            final profile = UserProfile.fromJson(data['user']);
            await profileService.saveProfile(profile);
            // Login successful
            showCustomSnackBar(context, '✔️ Login Successful');
            Navigator.pushReplacementNamed(context, '/home');

          } else {
            // Something went wrong
            // print(data["details"]);
            showCustomSnackBar(
              context,
              data["detail"] ?? "Invalid credentials",
              backgroundColor: Colors.red,
            );

          }

        } else {
          showCustomSnackBar(
            context,
            "Error: ${response.statusCode}, Invalid credentials",
            backgroundColor: Colors.red,
          );

        }
      } catch (e) {
        // ✅ Added: Catch network/API errors
        print(e);
        showCustomSnackBar(
          context,
          "Connection error: $e",
          backgroundColor: Colors.red,
        );

      } finally {
        setState(() => _isLoading = false); // ✅ Added: Stop loading
      }
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        fontFamily: 'Glacial',
        color: Color(0xFF00687A),
      ),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Color(0xFF00687A)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Color(0xFF00687A), width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFB4DBDC),
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          color: Color(0xFF00687A),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Color(0xFFB4DBDC),
        elevation: 0,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // 🏷️ Title
              Center(
                child: Text(
                  'Patient Login',
                  style: TextStyle(
                    fontFamily: 'Glacial',
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00687A),
                  ),
                ),
              ),
              SizedBox(height: 32),

              // 🔹 Username / Email / Fullname field
              TextFormField(
                controller: _usernameController,
                decoration: _inputDecoration('Username / Email / Full Name'),
                style: TextStyle(fontFamily: 'Glacial'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your identifier';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),

              // 🔒 Password field
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: _inputDecoration('Password').copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: Color(0xFF00687A),
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                style: TextStyle(fontFamily: 'Glacial'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/forgot-password'),
                  child: Text(
                    "Forgot Password?",
                    style: TextStyle(
                      fontFamily: 'Glacial',
                      color: Color(0xFF00687A),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 24),

              // 🔘 Login Button
              ElevatedButton(
                onPressed: _isLoading ? null : _submitLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF00687A),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  textStyle: TextStyle(
                    fontFamily: 'Glacial',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isLoading // ✅ Added: Loading indicator
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text('Login'),
              ),
              SizedBox(height: 12),

              // 🔗 Register redirect
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/register'),
                child: Text(
                  'Don’t have an account? Register now',
                  style: TextStyle(
                    fontFamily: 'Glacial',
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
