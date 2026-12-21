import 'package:get/get.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';
import 'package:s_k_collection/src/modules/admin_module/announcements/controller/admin_announcements_controller.dart';

class AdminAnnouncementsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AdminAnnouncementsController>(
      () => AdminAnnouncementsController(
        repository: Get.find<IApiRepository>(),
      ),
    );
  }
}
