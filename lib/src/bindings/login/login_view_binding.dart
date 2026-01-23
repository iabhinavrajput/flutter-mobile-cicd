import 'package:get/get.dart';
import 'package:todo/src/controllers/login_controller/login_controller.dart';

class LoginViewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LoginController>(() => LoginController());
  }
}
