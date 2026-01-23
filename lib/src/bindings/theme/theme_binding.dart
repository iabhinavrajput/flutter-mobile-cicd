import 'package:get/get.dart';
import 'package:todo/src/controllers/theme_controller/theme_controller.dart';

class ThemeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ThemeController>(() => ThemeController());
  }
}
