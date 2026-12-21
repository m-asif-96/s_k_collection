import 'package:get/get.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';
import 'package:s_k_collection/src/modules/admin_module/categories/controller/admin_categories_controller.dart';

class AdminCategoriesBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminCategoriesController>(
      () => AdminCategoriesController(repository: Get.find<IApiRepository>()),
    );
  }
}
