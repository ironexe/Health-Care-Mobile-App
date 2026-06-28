// ignore_for_file: unnecessary_string_escapes

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SymptomCard extends StatelessWidget {
  final String title;
  final String image;

  const SymptomCard({Key? key, required this.title, required this.image})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: GestureDetector(
        onTap: () {
          _showSymptomInfo(context); // Show symptom info when image is tapped
        },
        child: Column(
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: AssetImage(image),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: 5),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSymptomInfo(BuildContext context) async {
    // Fetch symptom info from Firestore based on the title
    final QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore.instance
        .collection('infos')
        .where('title', isEqualTo: title)
        .get();

    if (snapshot.docs.isNotEmpty) {
      final String infoText = snapshot.docs.first.data()['text'];
      _showInfoDialog(context, 'Symptom Information', infoText);
    } else {
      _showInfoDialog(context, 'Symptom Information', 'No information available');
    }
  }

  void _showInfoDialog(BuildContext context, String title, String infoText) {
    // Show info in a dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(infoText),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text("Close"),
            ),
          ],
        );
      },
    );
  }
}

List<Map<String, String>> getSymptoms() {
  // You can fetch symptoms from an API or database
  // For now, let's return some hardcoded symptoms
  return [
    {'title': 'Fièvre et frissons', 'image': 'assets/fever.jpg'},
    {'title': 'Toux persistante', 'image': 'assets/cough.jpg'},
    {'title': 'Perte de mémoire', 'image': 'assets/alz.jpg'},
    // Add more symptoms as needed
  ];
}
