// import 'package:ex_store/app/data/models/category.res.model.dart';
// import 'package:ex_store/app/data/provider/categoryProvider.dart';
// import 'package:get/get.dart';
//
// class CategoryController extends GetxController {
//   static CategoryController get instance => Get.find();
//
//   // Observables
//   final isLoading = false.obs;
//   final errorMessage = RxString('');
//   final _categoryProvider = Get.put(CategoryProvider());
//   final RxList<Data> allCategories = <Data>[].obs;
//   final RxList<Data> featuredCategories = <Data>[].obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//     fetchCategories();
//   }
//
//   Future<void> fetchCategories() async {
//     try {
//       errorMessage.value = '';
//       isLoading.value = true;
//       allCategories.clear();
//       featuredCategories.clear();
//
//       final response = await _categoryProvider.getCategories();
//
//       if (response.success == true && response.data != null) {
//         allCategories.assignAll(response.data!);
//
//         // For featured categories - either take first 8 or filter by some property
//         featuredCategories.assignAll(
//           allCategories
//               .take(8)
//               .where((category) => category.image != null)
//               .toList(),
//         );
//       } else {
//         throw response.data == null
//             ? 'No categories data available'
//             : 'API request failed';
//       }
//     } catch (e) {
//       errorMessage.value = e.toString();
//       Get.snackbar(
//         'Error',
//         'Failed to load categories: ${e.toString()}',
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   Data? getCategoryById(int id) {
//     try {
//       return allCategories.firstWhere((category) => category.id == id);
//     } catch (e) {
//       return null;
//     }
//   }
//
//   List<Data> searchCategories(String query) {
//     return allCategories
//         .where(
//           (category) =>
//               category.name?.toLowerCase().contains(query.toLowerCase()) ??
//               false,
//         )
//         .toList();
//   }
// }
