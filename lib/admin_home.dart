import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tkhrbi9a/Users_Page.dart';
import 'package:tkhrbi9a/allapp.dart';

class AdminHomePage extends StatelessWidget {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
      final TextEditingController _emailController = TextEditingController(); // Define _emailController
  final TextEditingController _passwordController = TextEditingController(); // Define _passwordController
  final TextEditingController _doctorIdController = TextEditingController(); // Define _doctorIdController


void _addDoctor(BuildContext context) {
  String? _email;
  String? _password;
  String? _doctorId;
  String? _specialty;

  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('Add Doctor'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                onChanged: (value) => _email = value.trim(),
                decoration: InputDecoration(labelText: 'Email'),
              ),
              TextField(
                onChanged: (value) => _password = value.trim(),
                decoration: InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
              TextField(
                onChanged: (value) => _doctorId = value.trim(),
                decoration: InputDecoration(labelText: 'Doctor ID'),
              ),
                                DropdownButtonFormField<String>(
                    value: _specialty,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a specialty';
                      }
                      return null;
                    },
                    decoration: InputDecoration(labelText: 'Specialty'),
                    onChanged: (String? newValue) {
                      setState(() {
                        _specialty = newValue;
                      });
                    },
                    items: ['Psychiatrie', 'Pneumologie', 'Radiothérapie']
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),

            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              var result = await _createUser(
                _email!,
                _password!,
                'doctor',
                doctorId: _doctorId!,
                specialty: _specialty!, // Pass the specialty parameter
              );
              Navigator.pop(context);
              if (result != null) {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: Text('Error'),
                      content: Text(result),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text('OK'),
                        ),
                      ],
                    );
                  },
                );
              }
            },
            child: Text('Add'),
          ),
        ],
      );
    },
  );
}

// Function to create a new user
Future<String?> _createUser(String email, String password, String userType, {String? doctorId, String? specialty}) async {
  try {
    UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // Store user data in Firestore
    Map<String, dynamic> userData = {
      'email': email,
      'userType': userType,
      if (userType == 'doctor') 'doctorId': doctorId,
      if (userType == 'doctor') 'specialty': specialty, // Include doctor specialty if userType is doctor
    };

    await _firestore.collection('users').doc(userCredential.user!.uid).set(userData);

    return null; // Return null if user creation succeeds
  } catch (e) {
    print('Error creating user: $e');
    return 'Error creating user: $e'; // Return error message if user creation fails
  }
}

void _addPatient(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('Add Patient'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              var result = await _createUser(
                _emailController.text.trim(),
                _passwordController.text.trim(),
                'patient',
              );
              Navigator.pop(context);
              if (result != null) {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: Text('Error'),
                      content: Text(result),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text('OK'),
                        ),
                      ],
                    );
                  },
                );
              }
            },
            child: Text('Add'),
          ),
        ],
      );
    },
  );
}


  void _showUsers(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => UsersPage()),
    );
  }

  void _logout(BuildContext context) {
    FirebaseAuth.instance.signOut();
    Navigator.pushReplacementNamed(context, '/');
  }

  void _showAppointments(BuildContext context) {
    // Navigate to the AllAppointmentsPage
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AllAppointmentsPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Home'),
        automaticallyImplyLeading: false, // Remove the back button
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () => _addPatient(context),
              icon: Icon(Icons.person_add, size: 40),
              label: Text('Add Patient', style: TextStyle(fontSize: 20)),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.all(20),
                minimumSize: Size(200, 100),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _addDoctor(context),
              icon: Icon(Icons.medical_services, size: 40),
              label: Text('Add Doctor', style: TextStyle(fontSize: 20)),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.all(20),
                minimumSize: Size(200, 100),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showUsers(context),
              icon: Icon(Icons.people, size: 40),
              label: Text('Show Users', style: TextStyle(fontSize: 20)),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.all(20),
                minimumSize: Size(200, 100),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _logout(context),
              icon: Icon(Icons.logout, size: 40),
              label: Text('Logout', style: TextStyle(fontSize: 20)),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.all(20),
                minimumSize: Size(200, 100),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showAppointments(context), // Call _showAppointments function
              icon: Icon(Icons.calendar_today, size: 40), // Add calendar icon
              label: Text('All Appointments', style: TextStyle(fontSize: 20)),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.all(20),
                minimumSize: Size(200, 100),
              ),
            ),

          ],
        ),
      ),
    );
  }
  
  void setState(VoidCallback fn) {
  // Update the widget's state
  fn();
}

}


