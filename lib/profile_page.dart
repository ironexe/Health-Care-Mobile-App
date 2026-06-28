import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tkhrbi9a/report.dart';


class ProfilePage extends StatefulWidget {
  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late User? _user;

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
            _nameController.text = data['name'] ?? '';
            _ageController.text = data['age'] ?? '';
            _dobController.text = data['dob'] ?? '';
          });
        }
      } catch (error) {
        print('Error fetching profile data: $error');
      }
    }
  }

  void _updateProfile() async {
    if (_user != null) {
      try {
        await _firestore.collection('users').doc(_user!.uid).update({
          'name': _nameController.text.trim(),
          'age': _ageController.text.trim(),
          'dob': _dobController.text.trim(),
        });

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Profile updated successfully'),
        ));
      } catch (error) {
        print('Error updating profile: $error');
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Failed to update profile. Please try again later.'),
        ));
      }
    }
  }

  void _viewReport(String appointmentId) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => ReportPage(appointmentId: appointmentId),
    ),
  );
}


  Future<List<DocumentSnapshot<Map<String, dynamic>>>> _fetchAppointments() async {
    List<DocumentSnapshot<Map<String, dynamic>>> appointments = [];
    if (_user != null) {
      try {
        QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
            .collection('app')
            .where('userId', isEqualTo: _user!.uid)
            .get();
        appointments = snapshot.docs;
      } catch (error) {
        print('Error fetching appointments: $error');
      }
    }
    return appointments;
  }

  Future<List<DocumentSnapshot<Map<String, dynamic>>>> _fetchReports(String appointmentId) async {
    List<DocumentSnapshot<Map<String, dynamic>>> reports = [];
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
          .collection('rapp')
          .where('appointmentId', isEqualTo: appointmentId)
          .get();
      reports = snapshot.docs;
    } catch (error) {
      print('Error fetching reports: $error');
    }
    return reports;
  }

void _cancelAppointment(String appointmentId) async {
  try {
    await _firestore.collection('app').doc(appointmentId).delete();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Appointment canceled successfully'),
      ),
    );
    setState(() {}); // Trigger a rebuild to refresh the appointment list
  } catch (error) {
    print('Error canceling appointment: $error');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Failed to cancel appointment. Please try again later.'),
      ),
    );
  }
}


  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text('Profile'),
    ),
    body: Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(labelText: 'Name'),
            enabled: _user != null, // Allow editing only if user is logged in
          ),
          TextField(
            controller: _ageController,
            decoration: InputDecoration(labelText: 'Age'),
            enabled: _user != null, // Allow editing only if user is logged in
          ),
          TextField(
            controller: _dobController,
            decoration: InputDecoration(labelText: 'Date of Birth'),
            enabled: _user != null, // Allow editing only if user is logged in
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: _updateProfile,
            child: Text('Update Profile'),
          ),
          SizedBox(height: 20),
          Text(
            'Appointments:',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: FutureBuilder<List<DocumentSnapshot<Map<String, dynamic>>>>(
              future: _fetchAppointments(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return CircularProgressIndicator();
                }

                if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}');
                }

                List<DocumentSnapshot<Map<String, dynamic>>>? appointments = snapshot.data;
                if (appointments == null || appointments.isEmpty) {
                  return Text('No appointments found.');
                }

return ListView.builder(
  itemCount: appointments.length,
  itemBuilder: (context, index) {
    Map<String, dynamic> appointmentData = appointments[index].data()!;
    String appointmentId = appointments[index].id;

    return FutureBuilder<List<DocumentSnapshot<Map<String, dynamic>>>>(
      future: _fetchReports(appointmentId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return CircularProgressIndicator();
        }

        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }

        List<DocumentSnapshot<Map<String, dynamic>>> reports = snapshot.data ?? [];
        bool hasReport = reports.isNotEmpty;

        return GestureDetector(
          onTap: () {
            _viewReport(appointmentId);
          },
          child: ListTile(
            title: Row(
              children: [
                Text('Doctor: ${appointmentData['doctorId']}'),
                SizedBox(width: 10),
                // Display text indicator for appointment with report
                if (hasReport) Text('Report Available'),
              ],
            ),
            subtitle: Text('Date : ${appointmentData['date']} ; Time: ${appointmentData['time']}'),
            trailing: ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Cancel Appointment'),
                    content: Text('Are you sure you want to cancel this appointment?'),
                    actions: [
                      TextButton(
                        onPressed: () {
                          _cancelAppointment(appointmentId);
                          Navigator.of(context).pop();
                        },
                        child: Text('Yes'),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        child: Text('No'),
                      ),
                    ],
                  ),
                );
              },
              child: Text('Cancel'),
            ),
          ),
        );
      },
    );
  },
);              },
            ),
          ),
        ],
      ),
    ),
  );
}
}