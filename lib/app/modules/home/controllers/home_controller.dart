import 'package:ex_store/app/data/api/api_service.dart';
import 'package:ex_store/app/data/models/poster.res.model.dart' as PosterModel;
import 'package:ex_store/app/data/models/category.res.model.dart'
    as CategoryModel;
import 'package:ex_store/app/data/models/product.res.model.dart'
    as ProductModel;
import 'package:get/get.dart';

import '../../../data/models/category.res.model.dart';

class HomeController extends GetxController {
  static HomeController get instance => Get.find();
  final APIService _apiService = APIService.to;

  final RxList<CategoryModel.Category> categories =
      <CategoryModel.Category>[].obs;
  final RxList<PosterModel.Poster> posters = <PosterModel.Poster>[].obs;
  final RxList<ProductModel.Product> products = <ProductModel.Product>[].obs;
  final RxBool isLoading = false.obs;
  final carouselCurrentIndex = 0.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    fetchCategories();
    fetchPosters();
    fetchProducts();
    super.onInit();
  }

  void updatePageIndicator(index) {
    carouselCurrentIndex.value = index;
  }

  // ------- Get Categories -----------
  Future<void> fetchCategories() async {
    error.value = '';
    isLoading.value = true;
    try {
      final result = await _apiService.getCategories();
      categories.value = result;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  //  -----------------  Get Poster ------------
  Future<void> fetchPosters() async {
    error.value = '';
    isLoading.value = true;
    try {
      final result = await _apiService.getPosters();
      posters.value = result;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  //   ----------------- Get Product -------------
  Future<void> fetchProducts() async {
    error.value = '';
    isLoading.value = true;
    try {
      final result = await _apiService.getProducts();
      products.value = result;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
