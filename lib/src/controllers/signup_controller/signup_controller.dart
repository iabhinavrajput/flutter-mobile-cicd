import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:todo/src/resources/app_utils/app_utils.dart';
import 'package:todo/src/routes/app_routes.dart';

class SignupController extends GetxController {
  RxBool isLoading = false.obs;
  RxBool isPasswordVisible = false.obs;
  RxBool isConfirmPasswordVisible = false.obs;
  // Tests pass their own; the app uses the real one.
  SignupController({FirebaseAuth? auth, FirebaseDatabase? database})
    : _auth = auth ?? FirebaseAuth.instance,
      firebaseDatabase = (database ?? FirebaseDatabase.instance).ref();
  final FirebaseAuth _auth;
  final DatabaseReference firebaseDatabase;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPassController = TextEditingController();

  void togglePasswordVisibility() {
    isPasswordVisible.value = !isPasswordVisible.value;
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.value = !isConfirmPasswordVisible.value;
  }

  void signup() async {
    try {
      isLoading.value = true;

      if (nameController.text.isEmpty ||
          emailController.text.isEmpty ||
          passwordController.text.isEmpty ||
          confirmPassController.text.isEmpty) {
        AppUtils.isErrorSnackbar('Error', 'Enter all fields');
        return;
      } else if (passwordController.value.text !=
          confirmPassController.value.text) {
        AppUtils.isErrorSnackbar('Error', 'Password is not same');
        return;
      }

      final response = await _auth.createUserWithEmailAndPassword(
        email: emailController.value.text.toString(),
        password: passwordController.value.text.toString(),
      );

      final uid = response.user?.uid;
      await firebaseDatabase.child('users/$uid').set({
        'uid': uid,
        'name': nameController.value.text.trim(),
        'email': emailController.value.text.trim(),
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });

      AppUtils.isSuccessSnackbar(
        'Success',
        "Welcome ${nameController.text.trim()}",
      );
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
    nameController.dispose();
    passwordController.dispose();
    confirmPassController.dispose();
  }
}
