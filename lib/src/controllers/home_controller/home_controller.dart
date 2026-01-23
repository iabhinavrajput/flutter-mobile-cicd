import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:todo/src/resources/app_utils/app_utils.dart';

import 'package:todo/src/routes/app_routes.dart';

class HomeController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  void logout() {
    try {
      _auth.signOut();
      Get.offAllNamed(AppRoutes.login);
      AppUtils.isSuccessSnackbar('Success', 'Logout Success');
    } catch (e) {
      AppUtils.isErrorSnackbar('Login Failed', e.toString());
    }
  }
}
