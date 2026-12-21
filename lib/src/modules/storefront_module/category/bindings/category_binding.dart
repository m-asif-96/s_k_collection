import 'package:get/get.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';
import 'package:s_k_collection/src/modules/storefront_module/category/controller/category_controller.dart';

class CategoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<CategoryController>(
      () => CategoryController(repository: Get.find<IApiRepository>()),
    );
  }
}
