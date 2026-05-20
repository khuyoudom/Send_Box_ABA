import 'package:get/get.dart';
import '../controllers/aba_payment_controller.dart';

class AbaPaymentBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AbaPaymentController>(() => AbaPaymentController());
  }
}
