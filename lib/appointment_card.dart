import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'appointment_form.dart';
import 'login.dart'; // Import the login page

class AppointmentCard extends StatelessWidget {
  final String title;
  final String image;

  const AppointmentCard({Key? key, required this.title, required this.image})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        // Check if user is logged in
        final User? user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          // If not logged in, navigate to login page
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => LoginPage()),
          );
        } else {
          // If logged in, allow booking action
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AppointmentForm()),
          );
        }
      },
      child: Container(
        height: 200.0,
        margin: EdgeInsets.symmetric(horizontal: 16.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.0),
          color: Colors.blue,
          image: DecorationImage(
            image: AssetImage(image),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: Container(
            width: 400.0,
            height: 50.0,
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.5),
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: TextButton(
              onPressed: () async {
                // Check if user is logged in
                final User? user = FirebaseAuth.instance.currentUser;
                if (user == null) {
                  // If not logged in, navigate to login page
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LoginPage()),
                  );
                } else {
                  // If logged in, allow booking action
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AppointmentForm()),
                  );
                }
              },
              child: Text(
                'Book Now',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


List<Map<String, String>> getAppointments() {
  // Fetch appointments from an API or database
  // For now, let's return some hardcoded appointments
  return [
    {'title': 'Book Now', 'image': 'assets/appointment.jpg'},
    // Add more appointments as needed
  ];
}
