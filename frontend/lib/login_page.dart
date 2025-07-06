import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {


  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _submitLogin() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login Successful')),
      );
      Navigator.pushReplacementNamed(context, '/home'); // Navigate to home
    }
  }

  // 🔧 Common Boxed Input Decoration with green border on focus
  InputDecoration _boxDecoration(String label) {
    return InputDecoration(
      labelText: label,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.teal.shade300, width: 1.0),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        )
      ),

      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.teal.shade600, width: 2.0),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight:Radius.circular(2),
          bottomLeft: Radius.circular(2),
          bottomRight: Radius.circular(8),
        )
      ),
      //Optional: contentPadding if needed
      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    // ✳️ AppBar with back arrow
    appBar: AppBar(
    leading: IconButton(
    icon: Icon(Icons.arrow_back),
    color: Colors.teal,
    onPressed: () {
    Navigator.pop(context); // Navigate back
    },
    ),
    backgroundColor: Colors.teal.shade100,
    elevation: 0,
    ),

      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // ✳️ Centered Boxed Title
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
                    'Patient Login',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal.shade900,
                    ),
                  ),
                ),
              ),

              // ✳️ Email Field
              TextFormField(
                controller: _usernameController,
                decoration: _boxDecoration('Username'),
                validator: (value) =>
                value!.isEmpty ? 'Enter a valid username'
                    : null,
              ),
              SizedBox(height: 12),

              // 🔒 Password Field
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: _boxDecoration('Password').copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                validator: (value) =>
                value!.isEmpty ? 'Enter your password' : null,
              ),
              SizedBox(height: 20),

              // ✳️ Styled Login Button
              ElevatedButton(
                onPressed: _submitLogin,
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
                  foregroundColor:
                  MaterialStateProperty.all<Color>(Colors.white),
                  textStyle: MaterialStateProperty.all<TextStyle>(
                    TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                child: Text('Login'),
              ),

              // ✳️ Register Redirect Link
              TextButton(
                onPressed: () {
                  Navigator.pushNamed(context, '/register');
                },
                child: Text('Don’t have an account? Register now'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
