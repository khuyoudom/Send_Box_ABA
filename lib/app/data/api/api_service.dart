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
      final response = await _dio.post(
        '/register',
        data: {
          'username': username,
          'email': email,
          'password': password,
          'password_confirmation': confirmPassword,
        },
      );

      if (response.statusCode == 201) {
        final user = User.fromJson(response.data);

        // Save token
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', response.data['access_token']);

        return user;
      }
      return null;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Logout Account
  Future<bool> logout() async {
    try {
      final response = await _dio.post('/logout');

      if (response.statusCode == 200) {
        // Clear token
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('token');

        return true;
      }
      return false;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Login Account
  Future<User?> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/login',
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        print(response.data);
        final user = User.fromJson(response.data);

        // Save token
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', response.data['access_token']);

        return user;
      }
      return null;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ----------------- Category ---------------------
  Future<List<ModelResCategory.Category>> getCategories() async {
    try {
      final response = await _dio.get('/categories');

      if (response.statusCode == 200) {
        final categoryResponse = ModelResCategory.CategoryResModel.fromJson(
          response.data,
        );
        return categoryResponse.data ?? []; // Added null safety fallback
      } else {
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.message}');
    } catch (e) {
      throw Exception(
        'Unexpected error: $e',
      ); // Added catch-all exception handler
    }
  }

  // ------- Poster ------------

  Future<List<ModelResPoster.Poster>> getPosters() async {
    try {
      final response = await _dio.get('/posters');

      if (response.statusCode == 200) {
        final posterResModel = PosterModel.PosterResModel.fromJson(
          response.data,
        );
        return posterResModel.data ?? []; // Added null safety fallback
      } else {
        throw Exception('Failed to load posters: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      throw Exception('Failed to parse posters data');
    }
  }

  //  ---------- Products --------------
  Future<List<ModelResProduct.Product>> getProducts() async {
    try {
      final response = await _dio.get('/products');
      if (response.statusCode == 200) {
        final productResModel = ModelResProduct.ProductResModel.fromJson(
          response.data,
        );
        if (productResModel.success ?? false) {
          return productResModel.data ?? [];
        } else {
          throw Exception('API request was not successful');
        }
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Dio error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  // Get current user profile
  Future<User?> getUserProfile() async {
    try {
      final response = await _dio.get('/profile');

      if (response.statusCode == 200) {
        return User.fromJson(response.data);
      }
      return null;
    } on dio.DioException catch (e) {
      throw _handleError(e);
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
