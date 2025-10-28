import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_demo/screens/login_screen.dart';
import 'package:firebase_auth_demo/services/auth_services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// --- FAKE FIREBASE USER ---
class FakeUser extends Fake implements User {
  @override
  String get uid => '123';
}

// --- FAKE USER CREDENTIAL ---
class FakeUserCredential extends Fake implements UserCredential {
  @override
  User? get user => FakeUser();
}

// --- FAKE AUTH SERVICE ---
class FakeAuthService extends Fake implements AuthServices {
  @override
  Future<User?> loginWithEmail(String email, String password) async {
    if (email == 'test@test.com' && password == '123456') {
      return FakeUser();
    }
    return null;
  }

  @override
  Future<UserCredential?> signInWithGoogle() async {
    return FakeUserCredential();
  }
}

void main() {
  testWidgets('LoginScreen shows validation errors when empty', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(auth: FakeAuthService())),
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Please enter Email '), findsOneWidget);
    expect(find.text('Please enter Password'), findsOneWidget);
  });
}
