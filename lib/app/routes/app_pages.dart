import 'package:ex_store/app/middleware/auth_middleware.dart';
import 'package:ex_store/app/modules/authentication/views/authenticationWrapper.dart';
import 'package:get/get.dart';

import '../modules/authentication/bindings/authentication_binding.dart';
import '../modules/authentication/views/login_view.dart';
import '../modules/authentication/views/register_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/navigation/bindings/navigation_binding.dart';
import '../modules/navigation/views/navigation_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/profile_view.dart';
import '../modules/store/bindings/store_binding.dart';
import '../modules/store/views/store_view.dart';
import '../modules/wishlist/bindings/wishlist_binding.dart';
import '../modules/wishlist/views/wishlist_view.dart';
import '../modules/aba_payment/bindings/aba_payment_binding.dart';
import '../modules/aba_payment/views/aba_payment_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.NAVIGATION;

  static final routes = [
    GetPage(
      name: _Paths.AUTHENTICATION,
      page: () => AuthenticationWrapper(),
      binding: AuthenticationBinding(),
      children: [
        GetPage(name: _Paths.LOGIN, page: () => LoginView()),
        GetPage(name: _Paths.REGISTER, page: () => RegisterView()),
      ],
    ),
    GetPage(
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: _Paths.NAVIGATION,
      page: () => const NavigationView(),
      binding: NavigationBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: _Paths.STORE,
      page: () => const StoreView(),
      binding: StoreBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: _Paths.WISHLIST,
      page: () => const WishlistView(),
      binding: WishlistBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: _Paths.PROFILE,
      page: () => const ProfileView(),
      binding: ProfileBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: _Paths.ABA_PAYMENT,
      page: () => const AbaPaymentView(),
      binding: AbaPaymentBinding(),
    ),
  ];
}
