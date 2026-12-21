import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/controllers/cart_controller.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';

class CheckoutController extends GetxController {
  CheckoutController({required IApiRepository repository})
      : _repo = repository;

  final IApiRepository _repo;
  final CartController cart = Get.find<CartController>();

  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final cityController = TextEditingController();
  final notesController = TextEditingController();

  final paymentMethod = 'cod'.obs; // 'cod' | 'card'
  final purchasePopupConsent = false.obs;
  final isSubmitting = false.obs;
  final errorMessage = ''.obs;

  void selectPayment(String method) => paymentMethod.value = method;
  void toggleConsent(bool? value) =>
      purchasePopupConsent.value = value ?? false;

  Future<void> placeOrder() async {
    errorMessage.value = '';
    if (cart.isEmpty) {
      errorMessage.value = 'Your shopping bag is empty.';
      return;
    }
    if (!(formKey.currentState?.validate() ?? false)) return;

    isSubmitting.value = true;
    try {
      final order = await _repo.placeOrder(
        customerName: nameController.text,
        email: emailController.text,
        phone: phoneController.text,
        address: addressController.text,
        city: cityController.text,
        paymentMethod: paymentMethod.value,
        items: cart.items.toList(),
        subtotal: cart.subtotal,
        shippingFee: cart.shippingFee,
        purchasePopupConsent: purchasePopupConsent.value,
        notes: notesController.text,
      );

      await cart.clear();
      Get.offNamed(
        AppRoutes.orderPath(order.orderNumber),
        arguments: order,
      );
    } catch (_) {
      errorMessage.value =
          'Could not place your order right now. Please try again.';
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    cityController.dispose();
    notesController.dispose();
    super.onClose();
  }
}
