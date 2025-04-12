import 'package:get/get.dart';
import '../../../data/models/category.res.model.dart';
import '../../../data/provider/productProvider.dart';

class ProductController extends GetxController {
  static ProductController get instance => Get.find();

  final isLoading = false.obs;
  final products = [];

  @override
  void onInit() {
    super.onInit();
  }
}
