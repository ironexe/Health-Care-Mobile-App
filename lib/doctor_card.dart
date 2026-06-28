import 'package:flutter/material.dart';

class DoctorCard extends StatelessWidget {
  final String specialty;
  final String doctorId;
  final String email;

  const DoctorCard({Key? key, required this.specialty, required this.doctorId, required this.email})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(Icons.person),
        title: Text(doctorId),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Speciality: $specialty'),
            Text('Email: $email'),
          ],
        ),
        onTap: () {
          // Add onTap functionality if needed
        },
      ),
    );
  }
}
