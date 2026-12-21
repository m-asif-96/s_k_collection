import 'package:get/get.dart';
import 'package:s_k_collection/src/modules/storefront_module/cart/controller/cart_page_controller.dart';

class CartBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CartPageController>(() => CartPageController());
  }
}
