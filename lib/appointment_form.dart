import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AppointmentForm extends StatefulWidget {
  @override
  _AppointmentFormState createState() => _AppointmentFormState();
}

class DoctorListForm extends StatefulWidget {
  final Function(String, String) onDoctorSelected;

  const DoctorListForm({Key? key, required this.onDoctorSelected}) : super(key: key);

  @override
  _DoctorListFormState createState() => _DoctorListFormState();
}

class _DoctorListFormState extends State<DoctorListForm> {
  late List<String> _specialities;
  late List<String> _doctors;
  String _selectedSpecialty = '';

  @override
  void initState() {
    super.initState();
    _specialities = [];
    _doctors = [];
    _fetchSpecialities();
  }

  void _fetchSpecialities() async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot =
          await FirebaseFirestore.instance.collection('users').where('userType', isEqualTo: 'doctor').get();

      setState(() {
        _specialities = snapshot.docs.map((doc) => doc['specialty'] as String).toSet().toList();
      });
    } catch (e) {
      print('Error fetching specialities: $e');
    }
  }

  void _fetchDoctors(String speciality) async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('userType', isEqualTo: 'doctor')
          .where('specialty', isEqualTo: speciality)
          .get();

      setState(() {
        _doctors = snapshot.docs.map((doc) => doc['doctorId'] as String).toList();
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
        Text('Select Speciality', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        SizedBox(height: 5),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _specialities.map((speciality) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedSpecialty = speciality;
                  });
                  _fetchDoctors(speciality);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  margin: EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: _selectedSpecialty == speciality ? Colors.green : Colors.blue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    speciality,
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        SizedBox(height: 10),
        if (_selectedSpecialty.isNotEmpty)
          Text(
            'Select Doctor',
            style: TextStyle(fontSize: 16),
          ),
        SizedBox(height: 20),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _doctors.map((doctor) {
              return GestureDetector(
                onTap: () {
                  widget.onDoctorSelected(doctor, _specialities.firstWhere((element) => _doctors.contains(doctor)));
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  margin: EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    doctor,
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _AppointmentFormState extends State<AppointmentForm> {
  final _formKey = GlobalKey<FormState>();
  late String _name = '';
  late String _email = '';
  late String _age = '';
  String _selectedDoctor = '';
  String _selectedSpeciality = '';
  DateTime? _selectedDate;
  String _selectedTime = '';
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isDoctorSelected = false;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
    _fetchScheduledAppointments();
  }

  List<String> _scheduledAppointments = [];

  Future<void> _fetchScheduledAppointments() async {
    try {
      QuerySnapshot<Map<String, dynamic>> snapshot =
          await FirebaseFirestore.instance.collection('app').get();

      setState(() {
        _scheduledAppointments = snapshot.docs
            .map((doc) => '${doc['doctorId']} ${doc['date']} ${doc['time']}')
            .toList();
      });
    } catch (e) {
      print('Error fetching scheduled appointments: $e');
    }
  }

  void _handleDateSelected(DateTime selectedDate) async {
    String formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);

    setState(() => _selectedDate = selectedDate);
  }

  Future<void> submitAppointment() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        // Format date for Firestore storage
        String formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate!);
        String combinedDateTime = '$_selectedDoctor $formattedDate $_selectedTime';

        // Check for existing appointment with same doctor, date, and time
        QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore.instance
            .collection('app')
            .where('doctorId_date_time', isEqualTo: combinedDateTime)
            .limit(1)
            .get();

        if (snapshot.docs.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('This doctor is already booked at this date and time. Please choose another.'),
            ),
          );
          return;
        }

        // No conflict, proceed with adding appointment
        await FirebaseFirestore.instance.collection('app').add({
          'doctorId': _selectedDoctor,
          'time': _selectedTime,
          'userId': user.uid,
          'name': _name,
          'email': _email,
          'age': _age,
          'status': '',
          'date': formattedDate, // Add date field
          'doctorId_date_time': combinedDateTime, // Combined string for conflict check
          // You can add more fields if needed
        });
        print('Appointment added successfully');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Appointment submitted successfully')),
        );
      } else {
        print('User not logged in');
      }
    } catch (e) {
      print('Error adding appointment: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit appointment. Please try again later.')),
      );
    }
  }

  Future<void> _fetchUserData() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot<Map<String, dynamic>> userData =
            await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

        setState(() {
          _name = userData['name'] ?? '';
          _email = userData['email'] ?? '';
          _age = userData['age'] ?? '';
        });
      }
    } catch (e) {
      print('Error fetching user data: $e');
    }
  }

  void _handleDoctorSelection(String doctorName, String speciality) {
    setState(() {
      _selectedDoctor = doctorName;
      _selectedSpeciality = speciality;
      _selectedDate = null;
      _selectedTime = '';
      _isDoctorSelected = true;
    });
  }

  void _chooseDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _selectedTime = '';
      });
    }
  }

Widget _buildTimeList() {
  if (_selectedDate == null) return SizedBox();

  List<String> availableTimes = [];
  List<String> takenTimes = _scheduledAppointments
      .where((appointment) => appointment.contains(DateFormat('yyyy-MM-dd').format(_selectedDate!)))
      .map((appointment) => appointment.split(' ')[2])
      .toList();

  for (int hour = 8; hour < 18; hour++) {
    String time = hour.toString().padLeft(2, '0') + ':00';
    if (takenTimes.contains(time)) {
      // Time slot is taken
      availableTimes.add('');
    } else {
      availableTimes.add(time);
    }
  }

  return Column(
    children: [
      Text('Select Time'),
      Wrap(
        spacing: 8.0,
        children: availableTimes.map((time) {
          if (time.isEmpty) {
            return Text('Unavailable',
                style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic));
          } else {
            bool isSelected = time == _selectedTime;
            return ChoiceChip(
              label: Text(time),
              selected: isSelected,
              onSelected: time.isEmpty ? null : (selected) => setState(() => _selectedTime = selected ? time : ''),
            );
          }
        }).toList(),
      ),
    ],
  );
}

  @override
  Widget build(BuildContext context) {
    bool isUserDataFetched = _name.isNotEmpty && _email.isNotEmpty && _age.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text('Appointment Form'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _buildForm(isUserDataFetched),
      ),
    );
  }

Widget _buildForm(bool isUserDataFetched) {
  if (!isUserDataFetched) {
    return Center(child: CircularProgressIndicator());
  }

  return Center(
    child: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            TextFormField(
              initialValue: _name,
              enabled: true,
              decoration: InputDecoration(labelText: 'Name'),
            ),
            TextFormField(
              initialValue: _email,
              enabled: true,
              decoration: InputDecoration(labelText: 'Email'),
            ),
            TextFormField(
              initialValue: _age,
              enabled: true,
              decoration: InputDecoration(labelText: 'Age'),
            ),
            SizedBox(height: 20),
            _isDoctorSelected
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      'Selected Doctor: $_selectedDoctor',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  )
                : DoctorListForm(
                    onDoctorSelected: _handleDoctorSelection,
                  ),
            SizedBox(height: 20),
            if (_isDoctorSelected)
              ElevatedButton(
                onPressed: _chooseDate,
                child: Text(_selectedDate == null ? 'Choose Date' : 'Change Date'),
              ),
            SizedBox(height: 20),
            _selectedDate != null
                ? Column(
                    children: [
                      Text('Selected Date: ${DateFormat('yyyy-MM-dd').format(_selectedDate!)}'),
                      SizedBox(height: 20),
                      _buildTimeList(),
                    ],
                  )
                : SizedBox(),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                if (_selectedDoctor.isEmpty ||
                    _selectedDate == null ||
                    _selectedTime.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Please select a doctor, date, and time'),
                    ),
                  );
                  return;
                }
                submitAppointment();
              },
              child: Text('Submit'),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: _resetForm,
              child: Text('Reset Appointment'),
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all(Color.fromARGB(255, 233, 212, 210)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void _resetForm() {
  setState(() {
    _name = _name;
    _email = _email;
    _age = _age;
    _selectedDoctor = '';
    _selectedSpeciality = '';
    _selectedDate = null;
    _selectedTime = '';
    _isDoctorSelected = false;
  });
}
}

void main() {
  runApp(MaterialApp(
    home: Scaffold(
      body: AppointmentForm(),
    ),
  ));
}
