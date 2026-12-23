// Stand-ins for Firebase, so that the tests need no network and no account.
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:todo/src/routes/app_routes.dart';

class FakeUser extends Fake implements User {
  @override
  String get uid => 'user-1';
}

class FakeCredential extends Fake implements UserCredential {
  @override
  User? get user => FakeUser();
}

/// Knows one account. Every other password is refused, as Firebase does it.
class FakeAuth extends Fake implements FirebaseAuth {
  FakeAuth({this.currentUser});

  @override
  final User? currentUser;
  final List<String> calls = [];

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    calls.add('sign in $email');
    if (password != 'right') {
      throw FirebaseAuthException(
        code: 'invalid-credential',
        message: 'Wrong email or password',
      );
    }
    return FakeCredential();
  }

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    calls.add('sign up $email');
    return FakeCredential();
  }
}

/// Keeps what was written, by path. [changes] plays the part of the server.
class FakeDatabase extends Fake implements FirebaseDatabase {
  final Map<String, Object?> written = {};
  final changes = StreamController<DatabaseEvent>.broadcast();
  bool offline = false;

  @override
  DatabaseReference ref([String? path]) => FakeReference(this, path ?? '');
}

class FakeReference extends Fake implements DatabaseReference {
  FakeReference(this.database, this.path);

  final FakeDatabase database;
  @override
  final String path;

  @override
  DatabaseReference child(String name) =>
      FakeReference(database, path.isEmpty ? name : '$path/$name');

  @override
  Future<void> set(Object? value) async {
    if (database.offline) throw Exception('no connection');
    database.written[path] = value;
  }

  @override
  Stream<DatabaseEvent> get onValue => database.changes.stream;
}

class FakeEvent extends Fake implements DatabaseEvent {
  FakeEvent(Object? value) : snapshot = FakeSnapshot(value);

  @override
  final DataSnapshot snapshot;
}

class FakeSnapshot extends Fake implements DataSnapshot {
  FakeSnapshot(this.value);

  @override
  final Object? value;
}

/// An app with empty pages: enough for messages and for "where did it go?".
Future<void> pumpApp(
  WidgetTester tester, {
  Widget first = const Text('start'),
}) async {
  Get.testMode = true;
  await tester.pumpWidget(
    GetMaterialApp(
      initialRoute: '/start',
      getPages: [
        GetPage(
          name: '/start',
          page: () => Scaffold(body: first),
        ),
        GetPage(
          name: AppRoutes.home,
          page: () => const Scaffold(body: Text('home page')),
        ),
        GetPage(
          name: AppRoutes.login,
          page: () => const Scaffold(body: Text('login page')),
        ),
      ],
    ),
  );
  await tester.pumpAndSettle();
}

/// Lets messages disappear, so that no timer is left when the test ends.
Future<void> finish(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}
