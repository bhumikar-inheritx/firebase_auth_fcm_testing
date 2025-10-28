import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth_demo/services/local_notification.dart';
import 'package:firebase_auth_demo/utils/validators.dart';
import 'package:flutter/material.dart';

Future<void> getShowDialog({
  bool isUpdate = false,
  String docId = '',
  required BuildContext context,
  required CollectionReference notesCollection,
  String currentName = '',
  String currentEmail = '',
}) async {
  GlobalKey<FormState> _formkey = GlobalKey<FormState>();
  TextEditingController name = TextEditingController(text: currentName);
  TextEditingController email = TextEditingController(text: currentEmail);
  return await showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(isUpdate ? "Edit User " : "Add User"),
      content: Form(
        key: _formkey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 30,
          children: [
            TextFormField(
              controller: name,
              keyboardType: TextInputType.text,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: InputDecoration(labelText: "Name"),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Please enter Name here";
                }
                if (!value.trim().isValidName()) {
                  return "Enter valid Name";
                }
                return null;
              },
            ),
            TextFormField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: InputDecoration(labelText: "Email"),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Please enter Name here";
                }
                if (!value.trim().isValidEmail()) {
                  return "Please enter valid Email ID";
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_formkey.currentState!.validate()) {
              String newName = name.text.trim();
              String newEmail = email.text.trim();
              if (newName.isEmpty || newEmail.isEmpty) return;

              if (isUpdate == true) {
                await notesCollection.doc(docId).update({
                  'name': newName,
                  'email': newEmail,
                  'updatedAt': FieldValue.serverTimestamp(),
                });
              } else {
                await notesCollection.add({
                  'name': newName,
                  'email': newEmail,
                  'createdAt': Timestamp.now(),
                });
                PushNotificationService.showNotification(
                  title: 'User Added',
                  body: '$newName has been added.',
                );
              }
              Navigator.pop(context, true);
              name.clear();
              email.clear();
            }
          },

          child: Text(isUpdate ? "Update " : "Add "),
        ),
      ],
    ),
  );
}
