import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ReportPage extends StatelessWidget {
  final String appointmentId;

  const ReportPage({required this.appointmentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Report Details'),
      ),
      body: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        future: FirebaseFirestore.instance.collection('rapp').doc(appointmentId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(child: Text('Report not found'));
          }

          // Extract report data
          Map<String, dynamic> reportData = snapshot.data!.data()!;
          return ListView(
            padding: EdgeInsets.all(16),
            children: [
              ListTile(
                title: Text('Patient Name: ${reportData['patientName']}'),
              ),
              ListTile(
                title: Text('Illness Type: ${reportData['illnessType']}'),
              ),
              ListTile(
                title: Text('Next Appointment Date: ${reportData['nextAppointmentDate']}'),
              ),
              ListTile(
                title: Text('Selected Time: ${reportData['selectedTime']}'),
              ),
            ],
          );
        },
      ),
    );
  }
}
