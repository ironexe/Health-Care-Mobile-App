import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminHomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Home'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
          IconButton(
            icon: Icon(Icons.people),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => UsersPage()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                // Add Patient
              },
              child: Text('Add Patient'),
            ),
            ElevatedButton(
              onPressed: () {
                // Add Doctor
              },
              child: Text('Add Doctor'),
            ),
          ],
        ),
      ),
    );
  }
}

class UsersPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Users'),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          return ListView(
            children: snapshot.data!.docs.map((DocumentSnapshot document) {
              final userData = document.data() as Map<String, dynamic>;
              final userType = userData['userType'] ?? 'No User Type'; // Provide a default value if userType is null
              return ListTile(
                title: Text(userData['email'] ?? 'No Email'),
                subtitle: Text(userType),
                trailing: IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () {
                    _deleteUser(document.id);
                  },
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Future<void> _deleteUser(String userId) async {
    try {
      // Delete user from Firebase Authentication
      await FirebaseAuth.instance.currentUser?.delete();
      
      // Delete user document from Firestore
      await FirebaseFirestore.instance.collection('users').doc(userId).delete();
    } catch (e) {
      print('Error deleting user: $e');
      // Handle error
    }
  }
}
