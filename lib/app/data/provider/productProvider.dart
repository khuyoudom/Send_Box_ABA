// import 'package:dio/dio.dart';
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../models/product.res.model.dart';
//
// class ProductProvider {
//   static ProductProvider get to => Get.find();
//
//   late final Dio _dio;
//   final String baseUrl = 'http://10.0.2.2:8000/api';
//
//   Future<ProductProvider> init() async {
//     _dio = Dio(
//       BaseOptions(
//         baseUrl: baseUrl,
//         headers: {
//           'Accept': 'application/json',
//           'Content-Type': 'application/json',
//         },
//         connectTimeout: const Duration(seconds: 30),
//         receiveTimeout: const Duration(seconds: 30),
//       ),
//     );
//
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
//           if (error.response?.statusCode == 401) {
//             Get.offAllNamed('/login');
//           }
//           return handler.next(error);
//         },
//       ),
//     );
//
//     return this;
//   }
//
//   Future<String?> _getToken() async {
//     final prefs = await SharedPreferences.getInstance();
//     return prefs.getString('token');
//   }
//
//   // Get All Products
//   Future<ProductResModel> getProducts({
//     int page = 1,
//     int limit = 10,
//     String? search,
//     int? categoryId,
//     int? brandId,
//   }) async {
//     try {
//       final response = await _dio.get(
//         '/products',
//         queryParameters: {
//           'page': page,
//           'limit': limit,
//           'search': search,
//           'category_id': categoryId,
//           'brand_id': brandId,
//         },
//       );
//
//       return ProductResModel.fromJson(response.data);
//     } on DioException catch (e) {
//       throw _handleDioError(e);
//     }
//   }
//
//   // Get Single Product
//   Future<Data> getProductById(int id) async {
//     try {
//       final response = await _dio.get('/products/$id');
//       return Data.fromJson(response.data['data']);
//     } on DioException catch (e) {
//       throw _handleDioError(e);
//     }
//   }
//
//   String _handleDioError(DioException e) {
//     if (e.response != null) {
//       if (e.response?.statusCode == 422) {
//         // Handle validation errors
//         final errors = e.response?.data['errors'];
//         if (errors is Map) {
//           return errors.values.join('\n');
//         }
//       }
//       return e.response?.data['message'] ?? 'An error occurred';
//     }
//     return 'Network error occurred. Please check your connection.';
//   }
// }
