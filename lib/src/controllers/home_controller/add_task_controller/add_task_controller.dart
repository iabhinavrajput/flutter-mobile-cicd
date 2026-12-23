import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:todo/src/resources/app_utils/app_utils.dart';

class AddTaskController extends GetxController {
  RxBool isLoading = false.obs;

  final TextEditingController taskController = TextEditingController();
  final TextEditingController descController = TextEditingController();

  // Tests pass their own; the app uses the real one.
  AddTaskController({FirebaseAuth? auth, FirebaseDatabase? database})
    : firebaseAuth = auth ?? FirebaseAuth.instance,
      _database = database ?? FirebaseDatabase.instance;
  final FirebaseAuth firebaseAuth;
  final FirebaseDatabase _database;

  Future<bool> addTask() async {
    if (taskController.text.trim().isEmpty) {
      AppUtils.isErrorSnackbar('Error', 'Enter the Task');
      return false;
    }

    try {
      isLoading.value = true;

      final uid = firebaseAuth.currentUser?.uid;
      if (uid == null) {
        isLoading.value = false;
        AppUtils.isErrorSnackbar('Error', 'User not logged in');
        return false;
      }

      final DatabaseReference ref = _database.ref('users/$uid/tasks');

      final String id = DateTime.now().millisecondsSinceEpoch.toString();

      await ref.child(id).set({
        'id': id,
        'task': taskController.text.trim(),
        'desc': descController.text.trim(),
        'status': "Pending",
        'isComplete': false,
        'createdAt': DateTime.now().millisecondsSinceEpoch.toString(),
      });

      taskController.clear();
      descController.clear();
      isLoading.value = false;

      return true;
    } catch (e) {
      isLoading.value = false;
      AppUtils.isErrorSnackbar('Error', 'Failed to save task');
      return false;
    }
  }

  @override
  void onClose() {
    taskController.dispose();
    descController.dispose();
    super.onClose();
  }
}
