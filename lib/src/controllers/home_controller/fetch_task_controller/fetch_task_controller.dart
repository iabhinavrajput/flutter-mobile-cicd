import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:todo/src/resources/app_utils/app_utils.dart';

class FetchTaskController extends GetxController {
  RxList<Map<String, dynamic>> items = <Map<String, dynamic>>[].obs;

  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;
  DatabaseReference? _taskRef;
  StreamSubscription<DatabaseEvent>? _streamSubscription;

  @override
  void onInit() {
    super.onInit();
    _startListening();
  }

  void _startListening() {
    final uid = firebaseAuth.currentUser?.uid;
    if (uid == null) {
      AppUtils.isErrorSnackbar('Error', 'Login again');
      return;
    }

    _taskRef = FirebaseDatabase.instance.ref('users/$uid/tasks');

    _streamSubscription = _taskRef!.onValue.listen(
      (event) {
        final data = event.snapshot.value;

        if (data == null) {
          items.clear();
          return;
        }

        final Map<dynamic, dynamic> map = data as Map<dynamic, dynamic>;

        items.value = map.values
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      },
      onError: (error) {
        // Handle permission denied and other errors gracefully
        print('Firebase listener error: $error');
        items.clear();
      },
    );
  }

  void stopListening() {
    _streamSubscription?.cancel();
    _streamSubscription = null;
    items.clear();
  }

  void deleteTask() async {}

  @override
  void onClose() {
    stopListening();
    super.onClose();
  }
}
