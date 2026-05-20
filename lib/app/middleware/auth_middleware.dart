import 'package:ex_store/app/modules/authentication/controllers/authentication_controller.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

import '../routes/app_pages.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final authController = Get.find<AuthenticationController>();

    // // If not logged in and trying to access protected route
    // if (!authController.isLoggedIn &&
    //     !route!.startsWith(Routes.AUTHENTICATION)) {
    //   return RouteSettings(name: '${Routes.AUTHENTICATION}${Routes.LOGIN}');
    // }
    //
    // // If logged in and trying to access auth route
    // if (authController.isLoggedIn && route!.startsWith(Routes.AUTHENTICATION)) {
    //   return RouteSettings(name: Routes.NAVIGATION);
    // }
    //
    // return null;
    // If not logged in and not already going to the auth route, redirect to login
    if (!authController.isLoggedIn && route != null && !route.startsWith(Routes.AUTHENTICATION)) {
      return const RouteSettings(name: '${Routes.AUTHENTICATION}${Routes.LOGIN}');
    }
    
    // If logged in and trying to access auth route, redirect to home/navigation
    if (authController.isLoggedIn && route != null && route.startsWith(Routes.AUTHENTICATION)) {
      return const RouteSettings(name: Routes.NAVIGATION);
    }
    
    return null;
  }
}
