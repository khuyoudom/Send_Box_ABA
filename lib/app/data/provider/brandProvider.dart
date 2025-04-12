import 'package:dio/dio.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/brand.res.model.dart';

class BrandProvider {
  static BrandProvider get to => Get.find();

  late final Dio _dio;
  final String baseUrl =
      'http://your-api-domain/api'; // Replace with your API URL

  Future<BrandProvider> init() async {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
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

  // Get All Brands
  Future<BrandResModel> getBrands({
    int page = 1,
    int limit = 10,
    String? search,
    int? subcategoryId,
  }) async {
    try {
      final response = await _dio.get(
        '/brands',
        queryParameters: {
          'page': page,
          'limit': limit,
          'search': search,
          'subcategory_id': subcategoryId,
        },
      );

      return BrandResModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Get Single Brand
  Future<Data> getBrandById(int id) async {
    try {
      final response = await _dio.get('/brands/$id');
      return Data.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  // Get Brands by Subcategory
  Future<BrandResModel> getBrandsBySubcategory(int subcategoryId) async {
    try {
      final response = await _dio.get(
        '/brands',
        queryParameters: {'subcategory_id': subcategoryId},
      );
      return BrandResModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  String _handleDioError(DioException e) {
    if (e.response != null) {
      if (e.response?.statusCode == 422) {
        // Handle validation errors
        final errors = e.response?.data['errors'];
        if (errors is Map) {
          return errors.values.join('\n');
        }
      }
      return e.response?.data['message'] ?? 'An error occurred';
    }
    return 'Network error occurred. Please check your connection.';
  }
}
