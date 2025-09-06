import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<AppUser?> signIn(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = userCredential.user;
      if (user != null) {
        DocumentSnapshot doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        if (doc.exists) {
          return AppUser.fromDocument(doc);
        }
      }
      return null;
    } catch (e) {
      throw Exception('Sign-in failed: $e');
    }
  }

  Future<AppUser?> signUp(String email, String password, String role,
      {String? shopName}) async {
    return signUpWithDetails(
      email: email,
      password: password,
      role: role,
      shopName: shopName,
    );
  }

  Future<AppUser?> signUpWithDetails({
    required String email,
    required String password,
    required String role,
    String? shopName,
    double? latitude,
    double? longitude,
    String? contact,
  }) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = userCredential.user;
      if (user != null) {
        String capitalizedRole = role.isNotEmpty
            ? role[0].toUpperCase() + role.substring(1).toLowerCase()
            : 'Patient';
        AppUser appUser = AppUser(
          uid: user.uid,
          email: user.email!,
          role: capitalizedRole,
          shopName: shopName,
          latitude: latitude,
          longitude: longitude,
          contact: contact,
        );
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set(appUser.toMap());

        if (capitalizedRole.toLowerCase() == 'medicalshop') {
          await FirebaseFirestore.instance
              .collection('shops')
              .doc(user.uid)
              .set({
            'shopName': shopName,
            'latitude': latitude,
            'longitude': longitude,
            'contact': contact,
          });
        }

        return appUser;
      }
      return null;
    } catch (e) {
      throw Exception('Sign-up failed: $e');
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
