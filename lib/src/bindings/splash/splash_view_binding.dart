import 'package:get/get.dart';
import 'package:todo/src/controllers/splash_controller/splash_controller.dart';

class SplashViewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SplashController>(() => SplashController());
  }
}
