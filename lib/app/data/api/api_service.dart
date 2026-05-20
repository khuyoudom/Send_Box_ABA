import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:dio/dio.dart';
import 'package:dio/dio.dart' as dio;
import 'package:ex_store/app/data/models/brand.res.model.dart';
import 'package:ex_store/app/data/models/category.res.model.dart'
    as ModelResCategory;
import 'package:ex_store/app/data/models/poster.res.model.dart'
    as ModelResPoster;
import 'package:ex_store/app/data/models/product.res.model.dart'
    as ModelResProduct;
import 'package:ex_store/app/data/models/user.res.model.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/poster.res.model.dart' as PosterModel;

class APIService extends GetxService {
  static APIService get to => Get.find();

  late final Dio _dio;
  final String baseUrl = 'http://192.168.10.227:8000/api'; // Android emulator

  Future<APIService> init() async {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Get token from shared preferences
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('token');

          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          return handler.next(options);
        },
        onError: (DioException error, handler) {
          if (error.response?.statusCode == 401) {
            // Handle unauthorized error - redirect to login
            Get.offAllNamed('/login');
          }
          return handler.next(error);
        },
      ),
    );

    return this;
  }

  // --------------------Authentication---------------------
  // Register Account
  Future<User?> register(
    String username,
    String email,
    String password,
    String confirmPassword,
  ) async {
    try {
      final mockUser = User(
        id: 1,
        username: username.isNotEmpty ? username : "DemoUser",
        fullname: username.isNotEmpty ? username : "Demo Customer",
        email: email.isNotEmpty ? email : "test@example.com",
        picture: "assets/images/user.jpg",
        phoneNumber: "+1234567890",
        sex: "Male",
        dob: "1995-01-01",
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', 'mock_token_12345');
      return mockUser;
    } catch (e) {
      print("Register error: $e");
      return null;
    }
  }

  // Logout Account
  Future<bool> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');
      return true;
    } catch (e) {
      return false;
    }
  }

  // Login Account
  Future<User?> login(String email, String password) async {
    try {
      // Load from static JSON file
      final String responseStr = await rootBundle.loadString('assets/json/profile.json');
      final Map<String, dynamic> data = json.decode(responseStr);
      final user = User.fromJson(data);

      // Save token
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', 'mock_token_12345');

      return user;
    } catch (e) {
      print("Error loading static login profile: $e");
      // Fallback
      final mockUser = User(
        id: 1,
        username: "TestUser",
        fullname: "Demo Customer",
        email: email.isNotEmpty ? email : "test@example.com",
        picture: "assets/images/user.jpg",
        phoneNumber: "+1234567890",
        sex: "Male",
        dob: "1995-01-01",
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', 'mock_token_12345');
      return mockUser;
    }
  }

  // ----------------- Category ---------------------
  Future<List<ModelResCategory.Category>> getCategories() async {
    try {
      // Load from static JSON file
      final String responseStr = await rootBundle.loadString('assets/json/categories.json');
      final Map<String, dynamic> data = json.decode(responseStr);
      final categoryResponse = ModelResCategory.CategoryResModel.fromJson(data);
      return categoryResponse.data;
    } catch (e) {
      print("Error loading static categories: $e");
      return [];
    }
  }

  // ------- Poster ------------
  Future<List<ModelResPoster.Poster>> getPosters() async {
    try {
      // Load from static JSON file
      final String responseStr = await rootBundle.loadString('assets/json/posters.json');
      final Map<String, dynamic> data = json.decode(responseStr);
      final posterResModel = PosterModel.PosterResModel.fromJson(data);
      return posterResModel.data;
    } catch (e) {
      print("Error loading static posters: $e");
      return [];
    }
  }

  //  ---------- Products --------------
  Future<List<ModelResProduct.Product>> getProducts() async {
    try {
      // Load from static JSON file
      final String responseStr = await rootBundle.loadString('assets/json/products.json');
      final Map<String, dynamic> data = json.decode(responseStr);
      final productResModel = ModelResProduct.ProductResModel.fromJson(data);
      return productResModel.data ?? [];
    } catch (e) {
      print("Error loading static products: $e");
      return [];
    }
  }

  // Get current user profile
  Future<User?> getUserProfile() async {
    try {
      // Load from static JSON file
      final String responseStr = await rootBundle.loadString('assets/json/profile.json');
      final Map<String, dynamic> data = json.decode(responseStr);
      return User.fromJson(data);
    } catch (e) {
      print("Error loading static profile: $e");
      return User(
        id: 1,
        username: "TestUser",
        fullname: "Demo Customer",
        email: "test@example.com",
        picture: "assets/images/user.jpg",
        phoneNumber: "+1234567890",
        sex: "Male",
        dob: "1995-01-01",
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
      );
    }
  }

  // Error handling
  Exception _handleError(DioException error) {
    String errorMessage = 'An error occurred';

    if (error.response != null && error.response!.data != null) {
      try {
        if (error.response!.data is Map &&
            error.response!.data['message'] != null) {
          errorMessage = error.response!.data['message'];
        } else {
          errorMessage = error.response!.data.toString();
        }
      } catch (e) {
        errorMessage = 'Unknown error occurred';
      }
    } else {
      errorMessage = error.message ?? 'Network error occurred';
    }

    return Exception(errorMessage);
  }
}
