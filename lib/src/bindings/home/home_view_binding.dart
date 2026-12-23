import 'package:get/get.dart';
import 'package:todo/src/controllers/home_controller/add_task_controller/add_task_controller.dart';
import 'package:todo/src/controllers/home_controller/fetch_task_controller/fetch_task_controller.dart';
import 'package:todo/src/controllers/home_controller/home_controller.dart';

class HomeViewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<AddTaskController>(() => AddTaskController());
    Get.lazyPut<FetchTaskController>(() => FetchTaskController());
  }
}
