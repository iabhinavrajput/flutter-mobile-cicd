import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:todo/src/routes/app_routes.dart';

class SplashController extends GetxController {
  final auth = FirebaseAuth.instance.currentUser;

  @override
  void onInit() {
    super.onInit();
    _checkSession();
  }

  void _checkSession() {
    // Timer(Duration(seconds: 3), () {
    //   Get.offAllNamed(AppRoutes.login);
    // });

    if (auth?.uid != null) {
      Timer(Duration(seconds: 3), () {
        Get.offAllNamed(AppRoutes.home);
      });
    } else {
      Timer(Duration(seconds: 3), () {
        Get.offAllNamed(AppRoutes.login);
      });
    }
  }
}
