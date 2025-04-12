import 'package:ex_store/app/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../home/controllers/home_controller.dart';
import '../../home/views/home_view.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../profile/views/profile_view.dart';
import '../../store/controllers/store_controller.dart';
import '../../store/views/store_view.dart';
import '../../wishlist/controllers/wishlist_controller.dart';
import '../../wishlist/views/wishlist_view.dart';

class NavigationController extends GetxController {
  final RxInt selectedIndex = 0.obs;

  // Screens corresponding to each navigation item
  final List<Widget> screens = [
    // Use GetBuilder for each screen to maintain state
    GetBuilder<HomeController>(
      init: HomeController(),
      builder: (_) => const HomeView(),
    ),
    GetBuilder<StoreController>(
      init: StoreController(),
      builder: (_) => const StoreView(),
    ),
    GetBuilder<WishlistController>(
      init: WishlistController(),
      builder: (_) => const WishlistView(),
    ),
    GetBuilder<ProfileController>(
      init: ProfileController(),
      builder: (_) => const ProfileView(),
    ),
  ];

  Widget get currentScreen => screens[selectedIndex.value];

  void changeScreen(int index) {
    selectedIndex.value = index;

    // Optional: Add page transition analytics
    _trackPageView(index);
  }

  void _trackPageView(int index) {
    final pageNames = ['Home', 'Store', 'Wishlist', 'Profile'];
    debugPrint('Navigated to ${pageNames[index]}');
  }
}
