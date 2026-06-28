import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorListForm extends StatefulWidget {
  final void Function(String doctorName, String selectedTime) onDoctorSelected;

  DoctorListForm({required this.onDoctorSelected, required void Function(String selectedDate) onDateSelected});

  @override
  _DoctorListFormState createState() => _DoctorListFormState();
}

class _DoctorListFormState extends State<DoctorListForm> {
  late List<String> _doctorNames;
  late String _selectedDoctor;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _doctorNames = [];
    _selectedDoctor = '';
    _fetchDoctorNames();
  }

Future<void> _fetchDoctorNames() async {
  try {
    QuerySnapshot querySnapshot = await _firestore
        .collection('users')
        .where('userType', isEqualTo: 'doctor')
        .get();
    setState(() {
      _doctorNames = querySnapshot.docs.map((doc) => doc['doctorId'].toString()).toList();
    });
  } catch (e) {
    print('Error fetching doctors: $e');
  }
}

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select a Doctor',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            itemCount: _doctorNames.length,
            itemBuilder: (BuildContext context, int index) {
              final doctorName = _doctorNames[index];
              return InkWell(
                onTap: () {
                  setState(() {
                    _selectedDoctor = doctorName;
                  });
                  widget.onDoctorSelected(_selectedDoctor, ''); // Clear selected time
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  child: Text(
                    doctorName,
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
