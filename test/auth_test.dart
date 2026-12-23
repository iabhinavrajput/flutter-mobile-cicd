import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:todo/src/controllers/login_controller/login_controller.dart';
import 'package:todo/src/controllers/signup_controller/signup_controller.dart';
import 'package:todo/src/views/auth/login/login_view.dart';

import 'fakes.dart';

void main() {
  tearDown(Get.reset);

  group('Login', () {
    testWidgets('empty fields never reach Firebase', (tester) async {
      await pumpApp(tester);
      final auth = FakeAuth();
      LoginController(auth: auth).login();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Enter email and password'), findsOneWidget);
      expect(auth.calls, isEmpty);
      await finish(tester);
    });

    testWidgets('the right password leads to the home page', (tester) async {
      await pumpApp(tester);
      final controller = LoginController(auth: FakeAuth());
      controller.emailController.text = 'a@example.com';
      controller.passwordController.text = 'right';
      controller.login();
      await finish(tester);

      expect(find.text('home page'), findsOneWidget);
      expect(controller.isLoading.value, isFalse);
    });

    testWidgets('a wrong password says why and stays', (tester) async {
      await pumpApp(tester);
      final controller = LoginController(auth: FakeAuth());
      controller.emailController.text = 'a@example.com';
      controller.passwordController.text = 'wrong';
      controller.login();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Wrong email or password'), findsOneWidget);
      await finish(tester);
      expect(find.text('home page'), findsNothing);
      expect(controller.isLoading.value, isFalse, reason: 'can try again');
    });

    testWidgets('the page hides the password until asked', (tester) async {
      Get.put(LoginController(auth: FakeAuth()));
      await pumpApp(tester, first: const LoginView());
      bool hidden() => tester
          .widgetList<EditableText>(find.byType(EditableText))
          .last
          .obscureText;

      expect(hidden(), isTrue);
      Get.find<LoginController>().togglePasswordVisibility();
      await tester.pump();
      expect(hidden(), isFalse);
    });
  });

  group('Sign up', () {
    SignupController filled(FakeAuth auth, FakeDatabase database) =>
        SignupController(auth: auth, database: database)
          ..nameController.text = ' Asha '
          ..emailController.text = 'asha@example.com'
          ..passwordController.text = 'secret-1'
          ..confirmPassController.text = 'secret-1';

    testWidgets('two different passwords create no account', (tester) async {
      await pumpApp(tester);
      final auth = FakeAuth();
      final controller = filled(auth, FakeDatabase());
      controller.confirmPassController.text = 'secret-2';
      controller.signup();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Password is not same'), findsOneWidget);
      expect(auth.calls, isEmpty);
      await finish(tester);
    });

    testWidgets('saves the profile, and never the password', (tester) async {
      await pumpApp(tester);
      final database = FakeDatabase();
      filled(FakeAuth(), database).signup();
      await finish(tester);

      final profile = database.written['users/user-1']! as Map;
      expect(profile['name'], 'Asha');
      expect(profile['email'], 'asha@example.com');
      expect(database.written.toString(), isNot(contains('secret-1')));
      expect(find.text('home page'), findsOneWidget);
    });
  });
}
