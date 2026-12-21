import 'package:get/get.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';
import 'package:s_k_collection/src/modules/storefront_module/order_confirmation/controller/order_confirmation_controller.dart';

class OrderConfirmationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrderConfirmationController>(
      () => OrderConfirmationController(
        repository: Get.find<IApiRepository>(),
      ),
    );
  }
}
