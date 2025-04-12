import 'package:ex_store/app/data/provider/categoryProvider.dart';
import 'package:get/get.dart';

import '../controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    //Get.putAsync(() => CategoryProvider().init());
  }
}
