import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:todo/src/resources/app_utils/app_utils.dart';
import 'package:todo/src/routes/app_routes.dart';

class ForgotController extends GetxController {
  RxBool isLoading = false.obs;
  final TextEditingController forgotEmailController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  void forgot() async {
    try {
      if (forgotEmailController.value.text.isEmpty) {
        AppUtils.isErrorSnackbar('Error', 'Enter email');
        return;
      }
      isLoading.value = true;
      await _auth.sendPasswordResetEmail(
        email: forgotEmailController.value.text.toString(),
      );
      Get.toNamed(AppRoutes.login);
      AppUtils.isSuccessSnackbar('Success', 'Link sent to email');
    } catch (e) {
      if (e is FirebaseAuthException) {
        AppUtils.isErrorSnackbar('Failed', e.message.toString());
      }
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void dispose() {
    super.dispose();
    forgotEmailController.dispose();
  }
}
