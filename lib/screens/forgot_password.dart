import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_demo/utils/validators.dart';
import 'package:flutter/material.dart';

import '../services/auth_services.dart';
import 'login_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final AuthServices auth;
  ForgotPasswordScreen({super.key, required this.auth});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final _firestore = FirebaseFirestore.instance;
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigoAccent,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  borderRadius: BorderRadiusGeometry.circular(20),
                  color: Colors.white,
                ),
                child: Form(
                  key: _formKey,
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      spacing: 20,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Enter your registered email",
                          style: TextStyle(
                            color: Colors.indigoAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),

                        TextFormField(
                          controller: emailController,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          decoration: InputDecoration(
                            labelText: "Email",
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "Please enter Password";
                            }
                            if (!value.trim().isValidEmail()) {
                              return "Please enter valid Password";
                            }
                            return null;
                          },
                        ),

                        _loading
                            ? CircularProgressIndicator()
                            : ElevatedButton(
                                onPressed: _checkEmailAndSendLink,
                                child: Text("Send Reset Link"),
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _checkEmailAndSendLink() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _loading = true);

      try {
        final email = emailController.text.trim();

        // email exists in Firestore
        final userDoc = await _firestore.collection('users').doc(email).get();

        if (!userDoc.exists) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("No user found with this email")),
          );
        } else {
          // Send password reset email
          await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Reset link sent to $email")));
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => LoginScreen(auth: widget.auth),
            ),
          );
        }
      } on FirebaseAuthException catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: ${e.message}")));
      } finally {
        setState(() => _loading = false);
      }
    }
  }
}
