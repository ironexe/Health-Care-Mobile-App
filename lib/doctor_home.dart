import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:tkhrbi9a/profile_doc.dart';

class DoctorHomePage extends StatefulWidget {
  @override
  _DoctorHomePageState createState() => _DoctorHomePageState();
}

class _DoctorHomePageState extends State<DoctorHomePage> {
  late String _doctorId = '';
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>(); // Define _formKey here

  @override
  void initState() {
    super.initState();
    _fetchDoctorId();
  }

  Future<void> _createReport(String appointmentId, String patientName, String currentAppointmentDate) async {
    TextEditingController illnessTypeController = TextEditingController();
    TextEditingController nextAppointmentDateController = TextEditingController();

    String? selectedTime;

    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Create Report'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  TextFormField(
                    initialValue: patientName,
                    enabled: false,
                    decoration: InputDecoration(labelText: 'Patient Name'),
                  ),
                  TextFormField(
                    controller: illnessTypeController,
                    decoration: InputDecoration(labelText: 'Illness Type'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter the illness type';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    initialValue: currentAppointmentDate,
                    enabled: false,
                    decoration: InputDecoration(labelText: 'Current Appointment Date'),
                  ),
                  TextFormField(
                    controller: nextAppointmentDateController,
                    decoration: InputDecoration(labelText: 'Next Appointment Date'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter the next appointment date';
                      }
                      return null;
                    },
                    onTap: () async {
                      // Show date picker when the text field is tapped
                      DateTime? selectedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (selectedDate != null) {
                        nextAppointmentDateController.text = DateFormat('yyyy-MM-dd').format(selectedDate);
                      }
                    },
                  ),
                  DropdownButtonFormField<String>(
                    value: selectedTime,
                    decoration: InputDecoration(labelText: 'Select Time'),
                    items: List.generate(
                      10,
                          (index) => DropdownMenuItem(
                        value: (8 + index).toString() + ":00",
                        child: Text((8 + index).toString() + ":00"),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        selectedTime = value;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select the time';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  // Handle report creation logic here
                  String illnessType = illnessTypeController.text;
                  String nextAppointmentDate = nextAppointmentDateController.text;

                  print('Creating report...');
                  print('Patient Name: $patientName');
                  print('Illness Type: $illnessType');
                  print('Current Appointment Date: $currentAppointmentDate');
                  print('Next Appointment Date: $nextAppointmentDate');
                  print('Selected Time: $selectedTime');

                  // Store the report data in Firestore
                  _uploadReport(appointmentId, patientName, illnessType, nextAppointmentDate, selectedTime!);

                  Navigator.of(context).pop();
                }
              },
              child: Text('Create'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _fetchDoctorId() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        DocumentSnapshot<Map<String, dynamic>> userData =
        await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        // Check if the user type is "doctor" before retrieving the doctor ID
        if (userData['userType'] == 'doctor') {
          setState(() {
            _doctorId = userData['doctorId'] ?? '';
          });
        }
      }
    } catch (e) {
      print('Error fetching doctor ID: $e');
    }
  }

  Future<void> _updateAppointmentStatus(String appointmentId, String status) async {
    try {
      await FirebaseFirestore.instance.collection('app').doc(appointmentId).update({
        'status': status,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Appointment status updated')),
      );
    } catch (e) {
      print('Error updating appointment status: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update appointment status')),
      );
    }
  }

Future<void> _uploadReport(String appointmentId, String patientName, String illnessType, String nextAppointmentDate, String selectedTime) async {
  try {
    // Upload report data to Firestore
    await FirebaseFirestore.instance.collection('rapp').doc(appointmentId).set({
      'appointmentId': appointmentId, // Include the appointment ID
      'patientName': patientName,
      'illnessType': illnessType,
      'nextAppointmentDate': nextAppointmentDate,
      'selectedTime': selectedTime,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Report uploaded successfully')),
    );
  } catch (e) {
    print('Error uploading report: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to upload report')),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Doctor Home'),
        automaticallyImplyLeading: false, // Remove the back button
        leading: IconButton( // Add button for profile picture
          icon: Icon(Icons.account_circle),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => DoctorProfilePage()), // Navigate to the ProfilePage
            );
          },
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              FirebaseAuth.instance.signOut(); // Sign out the user
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: _doctorId.isNotEmpty
          ? StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('app')
            .where('doctorId', isEqualTo: _doctorId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text('Error: ${snapshot.error}');
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
            return Center(child: Text('No appointments found for this doctor.'));
          }

          return ListView(
            children: snapshot.data!.docs.map((appointment) {
              // Format date
              String appointmentTime = appointment['time'];
              String formattedDate = appointment['date'];

              // Customize how each appointment is displayed
              return ListTile(
                title: Text('Patient Name: ${appointment['name']}'),
                subtitle: Text('Date: $formattedDate , Time : $appointmentTime'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Status: ${appointment['status'] ?? 'Unknown'}'),
                    SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () {
                        // Call a function to handle creating a report
                        _createReport(appointment.id, appointment['name'], formattedDate);
                      },
                      child: Text('Create Report'),
                    ),
                  ],
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('Update Appointment Status'),
                      content: Text('Do you want to accept or refuse this appointment?'),
                      actions: [
                        TextButton(
                          onPressed: () {
                            _updateAppointmentStatus(appointment.id, 'accepted');
                            Navigator.of(context).pop();
                          },
                          child: Text('Accept'),
                        ),
                        TextButton(
                          onPressed: () {
                            _updateAppointmentStatus(appointment.id, 'refused');
                            Navigator.of(context).pop();
                          },
                          child: Text('Refuse'),
                        ),
                      ],
                    ),
                  );
                },
              );
            }).toList(),
          );
        },
      )
          : Center(
        child: Text('No doctor ID found.'),
      ),
    );
  }
}

void main() {
  runApp(MaterialApp(
    home: DoctorHomePage(),
  ));
}

