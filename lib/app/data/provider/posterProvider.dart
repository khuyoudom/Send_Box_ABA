// import 'package:dio/dio.dart';
// import 'package:get/get.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../models/brand.res.model.dart';
// import '../models/poster.res.model.dart';
//
// class PosterProvider {
//   static PosterProvider get to => Get.find();
//
//   late final Dio _dio;
//   final String baseUrl = 'http://10.0.2.2:8000/api';
//
//   Future<PosterProvider> init() async {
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
//   // Get All Posters
//   Future<PosterResModel> getPosters({
//     int page = 1,
//     int limit = 10,
//     int? isActive,
//   }) async {
//     try {
//       final response = await _dio.get(
//         '/posters',
//         queryParameters: {'page': page, 'limit': limit, 'is_active': isActive},
//       );
//
//       return PosterResModel.fromJson(response.data);
//     } on DioException catch (e) {
//       throw _handleDioError(e);
//     }
//   }
//
//   // Toggle Poster Status
//   Future<bool> togglePosterStatus(int id, int isActive) async {
//     try {
//       final response = await _dio.patch(
//         '/posters/$id/status',
//         data: {'is_active': isActive},
//       );
//       return response.statusCode == 200;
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
