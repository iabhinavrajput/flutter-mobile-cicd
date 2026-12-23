import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:todo/src/resources/app_utils/app_utils.dart';
import 'package:todo/src/routes/app_routes.dart';

class LoginController extends GetxController {
  RxBool isLoading = false.obs;
  RxBool isPasswordVisible = false.obs;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  // Tests pass their own; the app uses the real one.
  LoginController({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;
  final FirebaseAuth _auth;

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void login() async {
    try {
      isLoading.value = true;
      if (emailController.text.isEmpty || passwordController.text.isEmpty) {
        AppUtils.isErrorSnackbar('Error', 'Enter email and password');
        return;
      }
      await _auth.signInWithEmailAndPassword(
        email: emailController.value.text.toString(),
        password: passwordController.value.text.toString(),
      );

      AppUtils.isSuccessSnackbar('Success', 'Login success');
      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      if (e is FirebaseAuthException) {
        AppUtils.isErrorSnackbar('Login Failed', e.message.toString());
      }
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void dispose() {
    super.dispose();
    emailController.dispose();
    passwordController.dispose();
  }
}
