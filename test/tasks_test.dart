import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:todo/src/controllers/home_controller/add_task_controller/add_task_controller.dart';
import 'package:todo/src/controllers/home_controller/fetch_task_controller/fetch_task_controller.dart';

import 'fakes.dart';

void main() {
  tearDown(Get.reset);

  group('Adding a task', () {
    testWidgets('is saved under the user, without extra spaces', (
      tester,
    ) async {
      await pumpApp(tester);
      final database = FakeDatabase();
      final controller = AddTaskController(
        auth: FakeAuth(currentUser: FakeUser()),
        database: database,
      );
      controller.taskController.text = '  Buy milk ';

      expect(await controller.addTask(), isTrue);
      final entry = database.written.entries.single;
      final task = entry.value! as Map;
      expect(entry.key, 'users/user-1/tasks/${task['id']}');
      expect(task['task'], 'Buy milk');
      expect(task['isComplete'], isFalse);
      expect(controller.taskController.text, isEmpty);
    });

    for (final (name, text, user, offline, message) in [
      ('without a text', '  ', FakeUser(), false, 'Enter the Task'),
      ('without a login', 'Buy milk', null, false, 'User not logged in'),
      ('offline', 'Buy milk', FakeUser(), true, 'Failed to save task'),
    ]) {
      testWidgets('$name fails, says so, and keeps the text', (tester) async {
        await pumpApp(tester);
        final database = FakeDatabase()..offline = offline;
        final controller = AddTaskController(
          auth: FakeAuth(currentUser: user),
          database: database,
        );
        controller.taskController.text = text;

        expect(await controller.addTask(), isFalse);
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text(message), findsOneWidget);
        expect(database.written, isEmpty);
        expect(controller.taskController.text, text);
        expect(controller.isLoading.value, isFalse);
        await finish(tester);
      });
    }
  });

  group('The list', () {
    late FakeDatabase database;
    late FetchTaskController controller;

    setUp(() {
      debugPrint = (_, {wrapWidth}) {};
      database = FakeDatabase();
      controller = FetchTaskController(
        auth: FakeAuth(currentUser: FakeUser()),
        database: database,
      )..onInit();
    });
    tearDown(() => debugPrint = debugPrintThrottled);

    Future<void> server(Object? value) async {
      database.changes.add(FakeEvent(value));
      await pumpEventQueue();
    }

    test('follows the server', () async {
      await server({
        '1': {'id': '1', 'task': 'Buy milk'},
        '2': {'id': '2', 'task': 'Call home'},
      });
      expect(controller.items.map((t) => t['task']), ['Buy milk', 'Call home']);

      await server(null);
      expect(controller.items, isEmpty);
    });

    test('shows nothing of an account after its logout', () async {
      await server({
        '1': {'id': '1', 'task': 'Buy milk'},
      });
      controller.stopListening();
      await server({
        '1': {'id': '1', 'task': 'Buy milk'},
      });
      expect(controller.items, isEmpty);
    });

    test('is empty when the server refuses', () async {
      await server({
        '1': {'id': '1', 'task': 'Buy milk'},
      });
      database.changes.addError(Exception('permission denied'));
      await pumpEventQueue();
      expect(controller.items, isEmpty);
    });
  });
}
