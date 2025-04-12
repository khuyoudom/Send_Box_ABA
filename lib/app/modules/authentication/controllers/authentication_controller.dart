import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/api/api_service.dart';
import '../../../data/models/user.res.model.dart';
import '../../../routes/app_pages.dart';

class AuthenticationController extends GetxController {
  final APIService _apiService = APIService.to;

  final Rx<User?> user = Rx<User?>(null);
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  // State Variables
  final obscurePassword = true.obs;
  final rememberMe = false.obs;
  // Form Controllers
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final usernameController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
  }

  Future<void> checkLoginStatus() async {
    isLoading.value = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token != null && token.isNotEmpty) {
        // Try to get user profile
        await _apiService.getUserProfile();
      }
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> login(String email, String password) async {
    isLoading.value = true;
    error.value = '';

    try {
      final result = await _apiService.login(email, password);

      if (result != null) {
        user.value = result;
        Get.offAllNamed('/navigation'); // Changed from /home to /main
        return true;
      }

      error.value = 'Login failed';
      return false;
    } catch (e) {
      error.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> register(
    String username,
    String email,
    String password,
    String confirmPassword,
  ) async {
    isLoading.value = true;
    error.value = '';

    try {
      final result = await _apiService.register(
        username,
        email,
        password,
        confirmPassword,
      );

      if (result != null) {
        user.value = result;
        Get.offAllNamed('/navigation');
        return true;
      }

      error.value = 'Registration failed';
      return false;
    } catch (e) {
      error.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  bool get isLoggedIn => user.value != null;

  /// Toggles password visibility
  void togglePasswordVisibility() => obscurePassword.toggle();

  /// Toggles remember me checkbox
  void toggleRememberMe(bool? value) => rememberMe(value ?? false);

  /// Navigates to register screen
  void goToRegister() => Get.toNamed(Routes.REGISTER);
}
