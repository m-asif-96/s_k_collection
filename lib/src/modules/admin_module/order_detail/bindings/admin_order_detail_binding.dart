import 'package:get/get.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';
import 'package:s_k_collection/src/modules/admin_module/order_detail/controller/admin_order_detail_controller.dart';

class AdminOrderDetailBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminOrderDetailController>(
      () => AdminOrderDetailController(repository: Get.find<IApiRepository>()),
    );
  }
}
