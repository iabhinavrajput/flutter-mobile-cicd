import 'package:get/get.dart';
import 'package:todo/src/controllers/forgot_controller/forgot_controller.dart';

class ForgotViewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ForgotController>(() => ForgotController());
  }
}
