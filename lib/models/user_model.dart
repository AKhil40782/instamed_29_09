import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String email;
  final String role;
  final String? shopName;
  final double? latitude;
  final double? longitude;
  final String? contact;

  AppUser({
    required this.uid,
    required this.email,
    required this.role,
    this.shopName,
    this.latitude,
    this.longitude,
    this.contact,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'role': role,
      'shopName': shopName,
      'latitude': latitude,
      'longitude': longitude,
      'contact': contact,
    };
  }

  factory AppUser.fromDocument(DocumentSnapshot doc) {
    // Use doc.data() to get the raw map
    final data = doc.data() as Map<String, dynamic>?;

    if (data == null) {
      // Handle case where document data is null (shouldn't happen since doc.exists is checked)
      return AppUser(
        uid: doc.id,
        email: '',
        role: 'Patient',
      );
    }

    return AppUser(
      uid: data['uid'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? 'Patient',
      shopName: data['shopName'] as String?,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      contact: data['contact'] as String?,
    );
  }
}
