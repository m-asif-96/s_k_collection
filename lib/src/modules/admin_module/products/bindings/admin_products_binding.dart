import 'package:get/get.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';
import 'package:s_k_collection/src/modules/admin_module/products/controller/admin_products_controller.dart';

class AdminProductsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminProductsController>(
      () => AdminProductsController(repository: Get.find<IApiRepository>()),
    );
  }
}
