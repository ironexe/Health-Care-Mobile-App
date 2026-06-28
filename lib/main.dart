import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'speciality_card.dart';
import 'symptom_card.dart';
import 'appointment_card.dart';
import 'doctor_card.dart';
import 'login.dart';
import 'profile_page.dart'; // Import the profile page

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyBt4ZypPoBDOWw2rPCHch4axnmhThrO0eE",
      appId: "1:26890370610:android:77c6c728e9db1f35c9462b",
      messagingSenderId: "26890370610",
      projectId: "tkhrbi9a-16795",
    ),
  );
  
  runApp(MyHealthCareApp());
}

class MyHealthCareApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Health Care Application',
      theme: ThemeData(
        primaryColor: Colors.blue,
        hintColor: Colors.blueAccent,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/', // Set the initial route
      routes: {
        '/': (context) => HomePage(), // Define the home page route
      },
    );
  }
}

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Stream<User?> _authStateStream;
  late Stream<QuerySnapshot<Map<String, dynamic>>> _doctorsStream;

  @override
  void initState() {
    super.initState();
    _authStateStream = FirebaseAuth.instance.authStateChanges();
    _doctorsStream = FirebaseFirestore.instance.collection('users').where('userType', isEqualTo: 'doctor').snapshots();

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Set the background color to white
      appBar: AppBar(
        title: Text('My Health Care'),
        automaticallyImplyLeading: false, // Disable back button
        actions: [
          _buildAuthButton(), 
          SizedBox(width: 10), 
          IconButton(
            icon: Icon(Icons.account_circle),
            onPressed: () {
              // Navigate to user profile page
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfilePage()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Find & Book Appointments',
              style: TextStyle(
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: getAppointments().map((appointment) {
                return AppointmentCard(
                  title: appointment['title']!,
                  image: appointment['image']!,
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Find Doctors',
              style: TextStyle(
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _doctorsStream,
              builder: (BuildContext context, AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot) {
                if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                }
                switch (snapshot.connectionState) {
                  case ConnectionState.waiting:
                    return CircularProgressIndicator();
                  default:
return Column(
  children: getDoctors(snapshot.data!).map((doctor) {
    return DoctorCard(
      specialty: doctor['specialty'],
      doctorId: doctor['doctorId'],
      email: doctor['email'],
    );
  }).toList(),
);
                }
              },
            ),
          ),

          Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Symptômes des maladies courantes',
              style: TextStyle(
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: getSymptoms().map((symptom) {
                return SymptomCard(
                  title: symptom['title']!,
                  image: symptom['image']!,
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Spécialités',
              style: TextStyle(
                fontSize: 24.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: getSpecialities().map((speciality) {
                return SpecialityCard(
                  title: speciality['title']!,
                  image: 'assets/${speciality['image']!}',
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthButton() {
    return StreamBuilder<User?>(
      stream: _authStateStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          final User? user = snapshot.data;
          if (user != null) {
            // If logged in, display Logout button
            return TextButton(
              onPressed: () {
                // Sign out the user
                FirebaseAuth.instance.signOut();
              },
              child: Text(
                'Logout',
                style: TextStyle(color: Color.fromRGBO(0, 0, 0, 1)),
              ),
            );
          } else {
            // If not logged in, display Login button
            return TextButton(
              onPressed: () {
                // Navigate to login page
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => LoginPage()),
                );
              },
              child: Text(
                'Login',
                style: TextStyle(color: const Color.fromARGB(255, 0, 0, 0)),
              ),
            );
          }
        } else {
          // Show a loading indicator while waiting for authentication state
          return CircularProgressIndicator();
        }
      },
    );
  }
}

List<Map<String, dynamic>> getDoctors(QuerySnapshot<Map<String, dynamic>> snapshot) {
  return snapshot.docs.map((DocumentSnapshot document) {
    return {
      'specialty': document['specialty'], // Assuming 'specialty' is a field in your 'users' collection
      'doctorId': document['doctorId'], // Assuming 'doctorId' is a field in your 'users' collection
      'email': document['email'], // Assuming 'email' is a field in your 'users' collection
    };
  }).toList();
}
