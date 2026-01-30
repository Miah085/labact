// user_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Jobseeker {
  final String id;
  final String firstName;
  final String surname;
  final String email;
  final String mobile;

  Jobseeker({
    required this.id,
    required this.firstName,
    required this.surname,
    required this.email,
    required this.mobile,
  });

  // Factory to convert Firestore Document to Jobseeker Object
  factory Jobseeker.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Jobseeker(
      id: doc.id,
      firstName: data['firstName'] ?? '',
      surname: data['surname'] ?? '',
      email: data['email'] ?? '',
      mobile: data['mobile'] ?? '',
    );
  }

  // Helper to get formatted full name for the list 
  String get fullName => "$firstName $surname";
}