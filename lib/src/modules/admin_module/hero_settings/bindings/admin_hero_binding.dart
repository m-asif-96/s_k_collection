import 'package:get/get.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';
import 'package:s_k_collection/src/modules/admin_module/hero_settings/controller/admin_hero_controller.dart';

class AdminHeroBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminHeroController>(
      () => AdminHeroController(repository: Get.find<IApiRepository>()),
    );
  }
}
