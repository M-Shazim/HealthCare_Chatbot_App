import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/config.dart';
import '../utils/snackbar_helper.dart';
import '../utils/validation_helper.dart'; // ✅ NEW

class RegistrationPage extends StatefulWidget {
  @override
  _RegistrationPageState createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _isLoading = false;
  PasswordStrength _passwordStrength = PasswordStrength.empty; // ✅ NEW

  final TextEditingController _FirstNameController = TextEditingController();
  final TextEditingController _LastNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _selectedGender;

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final String apiUrl = ApiConfig.register;

        final response = await http.post(
          Uri.parse(apiUrl),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({

            "username": _usernameController.text.trim(),
            "email": _emailController.text.trim(),
            "password": _passwordController.text.trim(),

            "first_name": _FirstNameController.text.trim(),
            "last_name": _LastNameController.text.trim(),

            "age": int.tryParse(_ageController.text.trim()) ?? 0,
            "gender": _selectedGender,
          }),
        );

        if (response.statusCode == 201 || response.statusCode == 200) {
          final data = jsonDecode(response.body);
          showCustomSnackBar(
            context,
            data["message"] ?? "Registered Successfully!",
            backgroundColor: const Color(0xFF00687A),
            // isBold: true,
            // fontSize: 15,
          );

          // ScaffoldMessenger.of(context).showSnackBar(
          //   SnackBar(
          //     content: Text(
          //       data["message"] ?? "Registered Successfully!",
          //       style: TextStyle(
          //         fontFamily: 'Glacial',
          //         fontWeight: FontWeight.bold,
          //         fontSize: 15,
          //         color: Colors.white,
          //       ),
          //     ),
          //     backgroundColor: Color(0xFF00687A),
          //     behavior: SnackBarBehavior.floating,
          //     shape: RoundedRectangleBorder(
          //       borderRadius: BorderRadius.circular(12),
          //     ),
          //     margin: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          //     duration: Duration(seconds: 3),
          //     elevation: 8,
          //   ),
          // );

          Navigator.pushReplacementNamed(context, '/login');
        } else {
          final data = jsonDecode(response.body);
          showCustomSnackBar(
            context,
            data["detail"] ?? "Registration failed",
            backgroundColor: Colors.red,
          );

          // ScaffoldMessenger.of(context).showSnackBar(
          //   SnackBar(
          //     content: Text(
          //       data["detail"] ?? "Registration failed",
          //       style: TextStyle(
          //         fontFamily: 'Glacial',
          //         color: Colors.white,
          //       ),
          //     ),
          //     backgroundColor: Colors.red,
          //   ),
          // );
        }
      } catch (e) {
        showCustomSnackBar(
          context,
          "Connection error: $e",
          backgroundColor: Colors.red,
        );

        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(
        //     content: Text(
        //       "Connection error: $e",
        //       style: TextStyle(
        //         fontFamily: 'Glacial',
        //         color: Colors.white,
        //       ),
        //     ),
        //     backgroundColor: Colors.red,
        //   ),
        // );
      } finally {
        setState(() => _isLoading = false);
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
      isDense: true, // 👈 Important to reduce extra height
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14), // ✅ Balanced padding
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // 🏷️ Title
                Center(
                  child: Text(
                    'Patient Registration',
                    style: TextStyle(
                      fontFamily: 'Glacial',
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00687A),
                    ),
                  ),
                ),

                SizedBox(height: 30),

                // 🧍 Full Name
                TextFormField(
                  controller: _FirstNameController,
                  decoration: _inputDecoration('First Name'),
                  validator: (value) => ValidationHelper.validateName(value, 'First name'),
                ),
                SizedBox(height: 14),
                TextFormField(
                  controller: _LastNameController,
                  decoration: _inputDecoration('Last Name'),
                  validator: (value) => ValidationHelper.validateName(value, 'Last name'),
                ),
                SizedBox(height: 14),
                // 👤 Username
                TextFormField(
                  controller: _usernameController,
                  decoration: _inputDecoration('Username'),
                  validator: ValidationHelper.validateUsername,
                ),
                SizedBox(height: 14),

                // 🎂 Age
                TextFormField(
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: _inputDecoration('Age'),
                  validator: ValidationHelper.validateAge,
                ),
                SizedBox(height: 14),

                // 🚻 Gender
            DropdownButtonFormField<String>(
              value: _selectedGender,
              decoration: _inputDecoration('Gender'),
              style: TextStyle(
                fontFamily: 'Glacial',
                fontSize: 16,
                color: Color(0xFF00687A),
              ),
              icon: Icon(Icons.arrow_drop_down, color: Color(0xFF00687A)),
              dropdownColor: Colors.white,
              items: ['Male', 'Female', 'Other']
                  .map((gender) => DropdownMenuItem(
                value: gender,
                child: Text(
                  gender,
                  style: TextStyle(
                    fontFamily: 'Glacial',
                    fontSize: 16,
                  ),
                ),
              ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedGender = value;
                });
              },
              validator: (value) => value == null ? 'Please select your gender' : null,
            ),

            SizedBox(height: 14),

                // 📧 Email
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _inputDecoration('Email'),
                  validator: ValidationHelper.validateEmail,
                ),
                SizedBox(height: 14),

                // 🔐 Password
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  onChanged: (value) {
                    setState(() {
                      _passwordStrength = ValidationHelper.getPasswordStrength(value);
                    });
                  },
                  decoration: _inputDecoration('Password').copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword ? Icons.visibility_off : Icons.visibility,
                        color: Colors.teal.shade700,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  validator: ValidationHelper.validatePassword,
                ),
                // ✅ Password Strength Indicator
                if (_passwordController.text.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 8, left: 4),
                    child: Row(
                      children: [
                        Text(
                          'Password Strength: ',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                        Text(
                          ValidationHelper.getPasswordStrengthText(_passwordStrength),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: ValidationHelper.getPasswordStrengthColor(_passwordStrength),
                          ),
                        ),
                      ],
                    ),
                  ),

                SizedBox(height: 30),

                // ✅ Register Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF00687A),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'Register',
                      style: TextStyle(
                        fontFamily: 'Glacial',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,

                      ),
                    ),
                  ),
                ),

                SizedBox(height: 14),

                // 🔁 Already registered
                Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/login');
                    },
                    child: Text(
                      'Already have an account? Login here',
                      style: TextStyle(
                        fontFamily: 'Glacial',
                        color: Color(0xFF00687A),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
