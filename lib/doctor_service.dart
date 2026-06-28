import 'package:cloud_firestore/cloud_firestore.dart';

Future<List<Map<String, dynamic>>> getDoctorsFromFirestore() async {
  try {
    // Query Firestore collection
    QuerySnapshot<Map<String, dynamic>> querySnapshot =
        await FirebaseFirestore.instance.collection('doctors').get();

    // Convert query snapshot to list of maps
    List<Map<String, dynamic>> doctors = querySnapshot.docs.map((doc) => doc.data()).toList();

    return doctors;
  } catch (e) {
    print('Error getting doctors: $e');
    return []; // Return empty list in case of error
  }
}
