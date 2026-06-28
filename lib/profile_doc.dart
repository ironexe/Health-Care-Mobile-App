import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorProfilePage extends StatefulWidget {
  @override
  _DoctorProfilePageState createState() => _DoctorProfilePageState();
}

class _DoctorProfilePageState extends State<DoctorProfilePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late User? _user;

  // Variables to hold doctor's profile data
  String? doctorId;
  String? specialty;
  String? email;

  // Editing controllers for TextFields
  TextEditingController? doctorIdController;
  TextEditingController? specialtyController;
  TextEditingController? emailController;

  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _fetchProfileData();
  }

  void _fetchProfileData() async {
    _user = _auth.currentUser;
    if (_user != null) {
      try {
        DocumentSnapshot<Map<String, dynamic>> snapshot =
            await _firestore.collection('users').doc(_user!.uid).get();

        if (snapshot.exists) {
          Map<String, dynamic> data = snapshot.data()!;
          setState(() {
            // Set doctor's profile data
            doctorId = data['doctorId'];
            specialty = data['specialty'];
            email = data['email'];

            // Initialize editing controllers
            doctorIdController = TextEditingController(text: doctorId);
            specialtyController = TextEditingController(text: specialty);
            emailController = TextEditingController(text: email);
          });
        }
      } catch (error) {
        print('Error fetching profile data: $error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Doctor Profile'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: () {
              setState(() {
                _isEditing = !_isEditing;
                if (!_isEditing) {
                  _saveChanges();
                }
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: doctorIdController,
              enabled: _isEditing,
              decoration: InputDecoration(labelText: 'Doctor ID'),
            ),
            SizedBox(height: 10),
            TextField(
              controller: specialtyController,
              enabled: _isEditing,
              decoration: InputDecoration(labelText: 'Specialty'),
            ),
            SizedBox(height: 10),
            TextField(
              controller: emailController,
              enabled: _isEditing,
              decoration: InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveChanges() async {
    try {
      await _firestore.collection('users').doc(_user!.uid).update({
        'doctorId': doctorIdController!.text,
        'specialty': specialtyController!.text,
        'email': emailController!.text,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile updated successfully')),
      );
    } catch (error) {
      print('Error saving profile changes: $error');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update profile')),
      );
    }
  }

  @override
  void dispose() {
    // Dispose editing controllers
    doctorIdController?.dispose();
    specialtyController?.dispose();
    emailController?.dispose();
    super.dispose();
  }
}
