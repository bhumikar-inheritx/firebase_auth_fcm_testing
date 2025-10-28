import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_demo/screens/login_screen.dart';
import 'package:firebase_auth_demo/services/local_notification.dart';
import 'package:flutter/material.dart';

import '../services/auth_services.dart';
import '../utils/widget/show_dialog.dart';

class DashboardScreen extends StatefulWidget {
  final AuthServices auth;
  const DashboardScreen({super.key, required this.auth});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late CollectionReference notesCollection;

  void initializeNotes() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.email != null) {
      notesCollection = FirebaseFirestore.instance
          .collection('users')
          .doc(user.email!)
          .collection('notes');
    } else {
      debugPrint("No user is logged in yet!");
    }
  }

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      initializeNotes();
    } else {
      // Navigate back to login screen
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LoginScreen(auth: widget.auth)),
        );
      });
    }
  }

  Future<void> deleteUser(String docId) async {
    await notesCollection.doc(docId).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Dashboard",
          style: TextStyle(color: Colors.white, fontSize: 30),
        ),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        actions: [
          ElevatedButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: Text("Do you want to log Out"),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () async {
                          Navigator.pop(context);
                          await widget.auth.signOutGoogle();
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  LoginScreen(auth: widget.auth),
                            ),
                            (route) => false,
                          );
                        },
                        child: Text("Yes"),
                      ),
                    ],
                  );
                },
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: notesCollection
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(child: CircularProgressIndicator());
                  }
                  final docs = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = docs[index].data() as Map<String, dynamic>;
                      return Column(
                        children: [
                          ListTile(
                            leading: Icon(Icons.person),
                            title: Text(data['name']),
                            subtitle: Text(data['email']),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                SizedBox(
                                  height: 40,
                                  width: 100,
                                  child: Row(
                                    children: [
                                      IconButton(
                                        onPressed: () => getShowDialog(
                                          isUpdate: true,
                                          docId: doc.id,
                                          context: context,
                                          currentName: data['name'],
                                          currentEmail: data['email'],
                                          notesCollection: notesCollection,
                                        ),
                                        icon: Icon(Icons.edit),
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          showDialog(
                                            context: context,
                                            builder: (context) {
                                              return AlertDialog(
                                                title: Text(
                                                  "Do you want to Delete",
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () {
                                                      Navigator.pop(context);
                                                    },
                                                    child: Text("Cancel"),
                                                  ),
                                                  TextButton(
                                                    onPressed: () {
                                                      print("Data deleted");
                                                      Navigator.pop(context);
                                                      deleteUser(doc.id);
                                                      PushNotificationService.showNotification(
                                                        title: 'User Deleted',
                                                        body:
                                                            '${data['name']} has been deleted.',
                                                      );
                                                    },
                                                    child: Text("Yes"),
                                                  ),
                                                ],
                                              );
                                            },
                                          );
                                        },
                                        icon: Icon(
                                          Icons.delete,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  data['updatedAt'] != null
                                      ? data['updatedAt'].toDate().toString()
                                      : data['createdAt'].toDate().toString(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          getShowDialog(
            isUpdate: false,
            context: context,
            notesCollection: notesCollection,
          );
        },
        backgroundColor: Colors.blueAccent,
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
