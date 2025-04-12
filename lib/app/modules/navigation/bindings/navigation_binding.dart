import 'package:get/get.dart';

import '../../home/controllers/home_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../store/controllers/store_controller.dart';
import '../../wishlist/controllers/wishlist_controller.dart';
import '../controllers/navigation_controller.dart';

class NavigationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => NavigationController());
    Get.lazyPut(() => HomeController());
    Get.lazyPut(() => StoreController());
    Get.lazyPut(() => WishlistController());
    Get.lazyPut(() => ProfileController());
  }
}
