import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/config.dart';
import '../utils/snackbar_helper.dart';

class ForgotPasswordPage extends StatefulWidget {
  @override
  _ForgotPasswordPageState createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitForgotPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.passwordResetRequest),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": _emailController.text.trim()}),
      );

      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        showCustomSnackBar(
          context,
          "📧 Password reset email sent successfully!",
        );
        Navigator.pop(context);
      } else {
        String errorMessage = "Failed to send reset email.";

        try {
          final data = jsonDecode(response.body);

          // ✅ Handle all common response shapes
          if (data is Map<String, dynamic>) {
            if (data.containsKey("detail")) {
              errorMessage = data["detail"];
            } else if (data.containsKey("message")) {
              errorMessage = data["message"];
            } else if (data.containsKey("error")) {
              errorMessage = data["error"];
            } else if (data.containsKey("email")) {
              final emailError = data["email"];
              if (emailError is List && emailError.isNotEmpty) {
                errorMessage = emailError.first;
              } else if (emailError is String) {
                errorMessage = emailError;
              }
            }
          }
        } catch (e) {
          print("Error parsing response: $e");
        }

        showCustomSnackBar(
          context,
          "❌ $errorMessage",
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      showCustomSnackBar(
        context,
        "⚠️ Network or server error: ${e.toString()}",
        backgroundColor: Colors.red,
      );
    } finally {
      setState(() => _isLoading = false);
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
      backgroundColor: const Color(0xFFB4DBDC),
      appBar: AppBar(
        title: const Text(
          'Forgot Password',
          style: TextStyle(
            fontFamily: 'Glacial',
            color: Color(0xFF00687A),
          ),
        ),
        backgroundColor: const Color(0xFFB4DBDC),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF00687A)),
      ),
      body: SafeArea(
        child: SingleChildScrollView( // ✅ Makes it mobile-friendly
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 20),

                Text(
                  "Enter your email address and we’ll send you a reset link.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Glacial',
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 30),

                TextFormField(
                  controller: _emailController,
                  decoration: _inputDecoration("Email"),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Email is required';
                    }
                    if (!value.contains('@')) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity, // ✅ Makes button full-width
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitForgotPassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00687A),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      textStyle: const TextStyle(
                        fontFamily: 'Glacial',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                        : const Text(
                      "Send Reset Link",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
