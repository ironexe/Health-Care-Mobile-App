import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'admin_home.dart'; // Import your admin home page
import 'doctor_home.dart'; // Import your doctor home page
import 'main.dart'; // Import your patient home page

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _errorMessage = '';
  bool _isLogin = true; // Flag to switch between login and sign-up forms

  Future<void> _signIn() async {
    try {
      if (_emailController.text == 'admin@example.com' &&
          _passwordController.text == 'adminpassword') {
        // Admin authentication
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => AdminHomePage()),
        );
      } else {
        // Regular user authentication
        final UserCredential? userCredential =
            await _auth.signInWithEmailAndPassword(
          email: _emailController.text,
          password: _passwordController.text,
        );
        final User? user = userCredential?.user;

        if (user != null) {
          // Retrieve user data to determine user type
          DocumentSnapshot<Map<String, dynamic>> snapshot =
              await _firestore.collection('users').doc(user.uid).get();
          String userType = snapshot['userType'];

          // Navigate based on user type
          if (userType == 'doctor') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => DoctorHomePage()),
            );
          } else if (userType == 'patient') {
            Navigator.pushReplacementNamed(context, '/');
          } else {
            // Handle unsupported user types or other cases
          }
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _signUp() async {
    try {
      final UserCredential? userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      final User? user = userCredential?.user;
      if (user != null) {
        // Add user data to Firestore
        await _firestore.collection('users').doc(user.uid).set({
          'email': user.email,
          'name': _nameController.text,
          'age': int.parse(_ageController.text),
          'dob': _dobController.text,
          'userType': 'patient', // Set userType to 'patient'
          // Add other user data as needed
        });
        // Perform sign-in after successful sign-up
        await _signIn();
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Login'),
      ),
      body: Padding(
        padding: EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20.0),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20.0),
            if (!_isLogin) ...[
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 20.0),
              TextField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Age',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 20.0),
              TextField(
                controller: _dobController,
                decoration: InputDecoration(
                  labelText: 'Date of Birth',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 20.0),
            ],
            ElevatedButton(
              onPressed: _isLogin ? _signIn : _signUp,
              child: Text(_isLogin ? 'Sign In' : 'Sign Up'),
            ),
            SizedBox(height: 10.0),
            TextButton(
              onPressed: () {
                setState(() {
                  _isLogin = !_isLogin; // Toggle between login and sign-up forms
                  _errorMessage = ''; // Clear error message
                });
              },
              child: Text(_isLogin
                  ? 'Don\'t have an account? Sign Up'
                  : 'Already have an account? Log In'),
            ),
            SizedBox(height: 10.0),
            if (_errorMessage.isNotEmpty)
              Text(
                _errorMessage,
                style: TextStyle(color: Colors.red),
              ),
          ],
        ),
      ),
    );
  }
}
