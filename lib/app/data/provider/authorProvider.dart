import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import '../models/user.res.model.dart';

class AuthorProvider {
  static AuthorProvider get to => Get.find();

  late final Dio _dio;
  final String baseUrl = 'http://10.0.2.2:8000/api'; // Android emulator

  Future<AuthorProvider> init() async {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) {
          if (error.response?.statusCode == 401) {
            Get.offAllNamed('/login');
          }
          return handler.next(error);
        },
      ),
    );

    return this;
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<Future<UserResModel>> register({
    required String username,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    try {
      final response = await _dio.post(
        '/register',
        data: {
          'username': username,
          'email': email,
          'password': password,
          'password_confirmation': confirmPassword,
        },
      );

      return _handleAuthResponse(response);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  Future<UserResModel> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      // Input validation
      final emailError = _validateEmail(email);
      final passwordError = _validatePassword(password);

      if (emailError != null) throw emailError;
      if (passwordError != null) throw passwordError;

      final stopwatch = Stopwatch()..start();
      debugPrint('Attempting login for $email');

      final response = await _dio.post(
        '/login',
        data: {'email': email.trim().toLowerCase(), 'password': password},
        options: Options(
          extra: {'remember_me': rememberMe},
          contentType: Headers.jsonContentType,
        ),
      );

      debugPrint('Login API call took ${stopwatch.elapsedMilliseconds}ms');

      final userRes = await _handleAuthResponse(response);
      await _secureTokenStorage(userRes.accessToken!, rememberMe);
      return userRes;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  String? _validateEmail(String email) {
    if (email.isEmpty) return 'Email cannot be empty';
    if (!GetUtils.isEmail(email)) return 'Please enter a valid email address';
    return null;
  }

  String? _validatePassword(String password) {
    if (password.isEmpty) return 'Password cannot be empty';
    if (password.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  Future<UserResModel> _handleAuthResponse(response) async {
    if (response.statusCode == 200) {
      final userRes = UserResModel.fromJson(response.data);
      if (userRes.accessToken == null) {
        throw 'Authentication failed: No token received';
      }
      return userRes;
    } else {
      throw _parseAuthError(response.data, response.statusCode);
    }
  }

  String _parseAuthError(dynamic errorData, int? statusCode) {
    if (statusCode == 401) {
      return 'Incorrect email or password';
    }

    if (errorData is Map<String, dynamic>) {
      // Handle Laravel validation errors
      if (errorData['errors'] is Map) {
        final errors = errorData['errors'] as Map;

        if (errors.containsKey('email')) {
          return errors['email'].join('\n');
        }

        if (errors.containsKey('password')) {
          return errors['password'].join('\n');
        }
      }

      return errorData['message'] ?? 'Authentication failed';
    }

    return 'An unknown error occurred';
  }

  Future<void> _secureTokenStorage(String token, bool rememberMe) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);

      if (rememberMe) {
        await prefs.setBool('remember_me', true);
      }
    } catch (e) {
      debugPrint('Token storage failed: $e');
      throw 'Could not save session. Please try again.';
    }
  }

  String _handleDioError(DioException e) {
    debugPrint("DioError: ${e.toString()}");

    if (e.response != null) {
      return _parseAuthError(e.response?.data, e.response?.statusCode);
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return "Connection timeout. Please check your internet.";
      case DioExceptionType.connectionError:
        return "No internet connection";
      case DioExceptionType.badCertificate:
        return "Security error occurred";
      default:
        return "Network error occurred";
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/logout');
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      await prefs.remove('remember_me');
    } catch (e) {
      debugPrint("Logout error: $e");
    }
  }
}
