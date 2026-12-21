import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/controllers/cart_controller.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';

class CartPageController extends GetxController {
  final CartController cart = Get.find<CartController>();

  List<CartItemModel> get items => cart.items;
  int get subtotal => cart.subtotal;
  int get shippingFee => cart.shippingFee;
  int get grandTotal => cart.grandTotal;
  bool get isEmpty => cart.isEmpty;

  void increment(CartItemModel item) =>
      cart.increment(item.product.id, item.selectedSize);

  void decrement(CartItemModel item) =>
      cart.decrement(item.product.id, item.selectedSize);

  void remove(CartItemModel item) =>
      cart.remove(item.product.id, item.selectedSize);

  void goToCheckout() => Get.toNamed(AppRoutes.checkout);
  void continueShopping() => Get.offAllNamed(AppRoutes.home);
}
