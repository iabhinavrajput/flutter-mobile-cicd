import 'package:get/get.dart';
import 'package:todo/src/controllers/signup_controller/signup_controller.dart';

class SignupViewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SignupController>(() => SignupController());
  }
}
