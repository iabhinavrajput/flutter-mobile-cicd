import 'package:get/get.dart';
import 'package:todo/src/controllers/profile_controller/profile_controller.dart';
import 'package:todo/src/controllers/theme_controller/theme_controller.dart';

class ProfileViewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileController>(() => ProfileController());
    Get.lazyPut<ThemeController>(() => ThemeController());
  }
}
