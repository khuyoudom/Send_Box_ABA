import 'package:ex_store/app/data/api/api_service.dart';
import 'package:ex_store/utils/theme/theme.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app/modules/authentication/controllers/authentication_controller.dart';
import 'app/modules/home/controllers/home_controller.dart';
import 'app/routes/app_pages.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Get.putAsync(() => SharedPreferences.getInstance());
  await Get.putAsync(() => APIService().init());
  Get.put(AuthenticationController());
  Get.put(HomeController());
  await Get.find<AuthenticationController>().checkLoginStatus();

  runApp(
    GetMaterialApp(
      title: "Application",
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ExAppTheme.lightTheme,
      darkTheme: ExAppTheme.darkTheme,
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
    ),
  );
}
