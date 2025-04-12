// import 'package:dio/dio.dart';
// import 'package:flutter/foundation.dart';
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../models/category.res.model.dart';
//
// class CategoryProvider extends GetxController {
//   static CategoryProvider get to => Get.find();
//
//   late final Dio _dio;
//   final String baseUrl = 'http://10.0.2.2:8000/api/';
//
//   // Initialize with optional Dio instance for testing
//   Future<CategoryProvider> init({Dio? dio}) async {
//     _dio =
//         dio ??
//         Dio(
//           BaseOptions(
//             baseUrl: baseUrl,
//             headers: {
//               'Accept': 'application/json',
//               'Content-Type': 'application/json',
//             },
//             connectTimeout: const Duration(seconds: 30),
//             receiveTimeout: const Duration(seconds: 30),
//           ),
//         );
//
//     _addInterceptors();
//     return this;
//   }
//
//   void _addInterceptors() {
//     _dio.interceptors.add(
//       InterceptorsWrapper(
//         onRequest: (options, handler) async {
//           final token = await _getToken();
//           if (token != null) {
//             options.headers['Authorization'] = 'Bearer $token';
//           }
//           return handler.next(options);
//         },
//         onError: (DioException error, handler) {
//           return handler.next(_handleDioError(error));
//         },
//       ),
//     );
//
//     // Add Logging Interceptor in debug mode
//     if (kDebugMode) {
//       _dio.interceptors.add(
//         LogInterceptor(
//           request: true,
//           responseBody: true,
//           requestBody: true,
//           error: true,
//         ),
//       );
//     }
//   }
//
//   Future<String?> _getToken() async {
//     try {
//       final prefs = await SharedPreferences.getInstance();
//       return prefs.getString('token');
//     } catch (e) {
//       if (kDebugMode) {
//         print('Error getting token: $e');
//       }
//       return null;
//     }
//   }
//
//   Future<CategoryResModel> getCategories() async {
//     try {
//       final response = await _dio.get('/categories');
//
//       if (response.data is Map<String, dynamic>) {
//         // If your API returns a single object with 'success' and 'data' fields
//         return CategoryResModel.fromJson(response.data);
//       } else if (response.data is List) {
//         // If your API returns a direct list of categories
//         return CategoryResModel(
//           success: true,
//           data:
//               (response.data as List)
//                   .map((json) => Data.fromJson(json))
//                   .toList(),
//         );
//       } else {
//         throw 'Invalid response format';
//       }
//     } on DioException catch (e) {
//       throw _handleDioError(e);
//     } catch (e) {
//       throw 'Failed to parse categories: $e';
//     }
//   }
//
//   // Handle Dio Errors
//   DioException _handleDioError(DioException error) {
//     final response = error.response;
//
//     if (kDebugMode) {
//       print('Dio Error: ${error.message}');
//       print('Status Code: ${response?.statusCode}');
//       print('Response Data: ${response?.data}');
//     }
//
//     switch (error.type) {
//       case DioExceptionType.connectionTimeout:
//         throw 'Connection timeout. Please check your internet connection.';
//       case DioExceptionType.sendTimeout:
//       case DioExceptionType.receiveTimeout:
//         throw 'Request timeout. Please try again.';
//       case DioExceptionType.badCertificate:
//         throw 'Invalid certificate. Please contact support.';
//       case DioExceptionType.badResponse:
//         switch (response?.statusCode) {
//           case 400:
//             throw response?.data['message'] ?? 'Bad request';
//           case 401:
//             Get.offAllNamed('/login');
//             throw 'Session expired. Please login again.';
//           case 403:
//             throw 'Access denied';
//           case 404:
//             throw 'Resource not found';
//           case 500:
//             throw 'Server error occurred';
//           default:
//             throw response?.data['message'] ?? 'Unknown error occurred';
//         }
//       case DioExceptionType.cancel:
//         throw 'Request was cancelled';
//       case DioExceptionType.connectionError:
//         throw 'No internet connection. Please check your network.';
//       case DioExceptionType.unknown:
//         throw 'Unknown error occurred. Please try again.';
//     }
//   }
// }
