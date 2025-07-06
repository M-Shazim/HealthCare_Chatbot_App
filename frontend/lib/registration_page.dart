import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RegistrationPage extends StatefulWidget {
  @override
  _RegistrationPageState createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  //final TextEditingController _genderController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _dobController = TextEditingController(); // ✳️ DOB controller added
  String? _selectedGender; // ✳️ Added for dropdown gender
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registered Successfully')),
      );
      Navigator.pushNamed(context, '/login');
    }
  }

  // 🔧 Common Boxed Input Decoration with green border on focus
  InputDecoration _boxDecoration(String label,) {
    final borderRadius = BorderRadius.only(
    topLeft: Radius.circular(8),
    bottomRight: Radius.circular(2),
    );


    return InputDecoration(
      labelText: label,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.teal.shade300, width: 1.0),
        borderRadius: borderRadius,

      ),

      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.teal.shade600, width: 2.0),
        borderRadius: borderRadius,
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🔁 Removed AppBar — we'll use custom title in body
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // ✳️ CUSTOM CENTERED BOXED TITLE
              Center(
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  margin: EdgeInsets.only(top: 20, bottom: 20),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.teal, width: 2),
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.teal.shade300,
                  ),
                  child: Text(
                    'Patient Registration',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal.shade900,
                    ),
                  ),
                ),
              ),

              TextFormField(
                controller: _nameController,
                decoration: _boxDecoration('Full Name'),
                validator: (value) =>
                value!.isEmpty ? 'Please enter your name' : null,
              ),
              SizedBox(height: 12),

              TextFormField(
                controller: _usernameController,
                decoration: _boxDecoration('Username'),
                validator: (value) =>
                value!.isEmpty ? 'Please enter your username' : null,
              ),
              SizedBox(height: 12),

              TextFormField(
                controller: _ageController,
                decoration: _boxDecoration('Age'),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly
                ],
                validator: (value) =>
                value!.isEmpty ? 'Please enter your age' : null,
              ),
              SizedBox(height: 12),

              // Gender Dropdown
              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: _boxDecoration('Gender'),
                items: ['Male', 'Female', 'Other']
                  .map((gender) => DropdownMenuItem(
                  value: gender,
                  child: Text(gender),
                ))
                  .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedGender = value;
                  });
                },
                validator: (value) =>
                    value == null ? 'Please select your gender' : null,
              ),
              SizedBox(height: 12),

              TextFormField(
                controller: _emailController,
                decoration: _boxDecoration('Email'),
                validator: (value) => value!.isEmpty || !value.contains('@')
                    ? 'Enter a valid email'
                    : null,
              ),
              SizedBox(height: 12),

              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: _boxDecoration('Password').copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword
                        ? Icons.visibility
                        : Icons.visibility_off),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (value) =>
                value!.length < 6 ? 'Password too short' : null,
              ),
              SizedBox(height: 20),

              ElevatedButton(
                onPressed: _submitForm,
                style: ButtonStyle(
                  backgroundColor:
                  MaterialStateProperty.resolveWith<Color>(
                        (Set<MaterialState> states) {
                      if (states.contains(MaterialState.pressed)) {
                        return Colors.teal.shade500;
                      }
                      return Colors.teal.shade700;
                    },
                  ),
                  foregroundColor: MaterialStateProperty.all<Color>(Colors.white),
                  textStyle: MaterialStateProperty.all<TextStyle>(
                    TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                child: Text('Register'),
              ),

              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/login');
                },
                child: Text('Already have an account? Login here'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
