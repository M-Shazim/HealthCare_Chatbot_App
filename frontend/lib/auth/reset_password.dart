import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/config.dart';
import '../utils/snackbar_helper.dart';

class ResetPasswordPage extends StatefulWidget {
  final String uid;
  final String token;

  const ResetPasswordPage({required this.uid, required this.token, Key? key})
      : super(key: key);

  @override
  _ResetPasswordPageState createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  Future<void> _submitResetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.passwordResetConfirm(widget.uid, widget.token)),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "new_password": _passwordController.text.trim(),
        }),
      );


      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        showCustomSnackBar(context, "✅ Password reset successful!");
        Navigator.pushReplacementNamed(context, '/login');
      } else {
        final data = jsonDecode(response.body);
        showCustomSnackBar(
          context,
          data["detail"] ?? "Failed to reset password.",
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      showCustomSnackBar(
        context,
        "Connection error: $e",
        backgroundColor: Colors.red,
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  InputDecoration _inputDecoration(String label, {bool withToggle = false, VoidCallback? toggle, bool obscure = false}) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(fontFamily: 'Glacial', color: Color(0xFF00687A)),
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
      suffixIcon: withToggle
          ? IconButton(
        icon: Icon(
          obscure ? Icons.visibility : Icons.visibility_off,
          color: Color(0xFF00687A),
        ),
        onPressed: toggle,
      )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFB4DBDC),
      appBar: AppBar(
        title: Text("Reset Password",
            style: TextStyle(fontFamily: 'Glacial', color: Color(0xFF00687A))),
        backgroundColor: Color(0xFFB4DBDC),
        elevation: 0,
        iconTheme: IconThemeData(color: Color(0xFF00687A)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                "Enter your new password below.",
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Glacial'),
              ),
              SizedBox(height: 24),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: _inputDecoration(
                  "New Password",
                  withToggle: true,
                  obscure: _obscurePassword,
                  toggle: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
                validator: (value) =>
                value == null || value.length < 6 ? 'Minimum 6 characters' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _confirmController,
                obscureText: _obscureConfirm,
                decoration: _inputDecoration(
                  "Confirm Password",
                  withToggle: true,
                  obscure: _obscureConfirm,
                  toggle: () {
                    setState(() => _obscureConfirm = !_obscureConfirm);
                  },
                ),
                validator: (value) =>
                value != _passwordController.text ? 'Passwords do not match' : null,
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submitResetPassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF00687A),
                  padding: EdgeInsets.symmetric(vertical: 14),
                  textStyle: TextStyle(fontFamily: 'Glacial', fontSize: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isLoading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text("Reset Password"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
