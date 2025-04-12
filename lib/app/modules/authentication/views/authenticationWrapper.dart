import 'package:ex_store/app/modules/authentication/views/register_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:ex_store/app/modules/authentication/controllers/authentication_controller.dart';

import '../../../routes/app_pages.dart';
import '../../navigation/views/navigation_view.dart';
import 'login_view.dart';

class AuthenticationWrapper extends StatelessWidget {
  final authController = Get.find<AuthenticationController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (authController.isLoading.value) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return Navigator(
        key: Get.nestedKey(1),
        initialRoute:
            authController.isLoggedIn ? Routes.NAVIGATION : Routes.LOGIN,
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case Routes.LOGIN:
              return GetPageRoute(settings: settings, page: () => LoginView());
            case Routes.REGISTER:
              return GetPageRoute(
                settings: settings,
                page: () => RegisterView(),
              );
            case Routes.NAVIGATION:
              return GetPageRoute(
                settings: settings,
                page: () => NavigationView(),
              );
            default:
              return GetPageRoute(
                settings: settings,
                page: () => NavigationView(),
              );
          }
        },
      );
    });
  }
}
