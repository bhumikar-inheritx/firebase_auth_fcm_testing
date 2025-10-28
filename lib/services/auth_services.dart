import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthServices {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<UserCredential?> signInWithGoogle() async {
    try {
      _googleSignIn.initialize(
        serverClientId:
            "615748567959-iidoecolc80a6qbl0l6m1qkbga3ba5bl.apps.googleusercontent.com",
      );
      final GoogleSignInAccount? googleUser = await _googleSignIn
          .authenticate();
      if (googleUser == null) {
        debugPrint("Google Sign-In canceled by user.");
        return null;
      }
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);

      await _firestore.collection('users').doc(userCredential.user!.email).set({
        'email': userCredential.user!.email,
        'name': userCredential.user!.displayName,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('loggedIn', true);

      return userCredential;
    } catch (e) {
      print("Google sign-in error: $e");
      return null;
    }
  }

  Future<User?> signUpWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _firestore.collection('users').doc(email).set({
        'email': email,
        'password': password,
        'createdAt': FieldValue.serverTimestamp(),
      });

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('loggedIn', true);

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        debugPrint("This email is already registered. Please log in.");
      } else {
        debugPrint("Sign Up error: ${e.message}");
      }
      return null;
    }
  }

  Future<User?> loginWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Update
      await FirebaseFirestore.instance.collection('users').doc(email).update({
        'password': password,
      });

      debugPrint("Password updated in Firestore!");

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('loggedIn', true);

      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        debugPrint("No user found for that email. Please sign up.");
      } else if (e.code == 'wrong-password') {
        debugPrint("Wrong password. Try again.");
      } else {
        debugPrint("Login error: ${e.message}");
      }
      return null;
    }
  }

  Future<void> signOutGoogle() async {
    await _googleSignIn.signOut();
    await _auth.signOut();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('loggedIn', false);

    debugPrint("LogOut");
  }
}
