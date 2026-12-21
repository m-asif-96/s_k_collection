import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/controllers/cart_controller.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/constants/app_endpoints.dart';
import 'package:s_k_collection/src/core/services/api_client/api_client.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/api_repository.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/firebase_api_repository.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';
import 'package:s_k_collection/src/core/services/storage/local_storage_service.dart';

/// Registers app-wide dependencies once at startup.
/// Automatically uses [FirebaseApiRepository] once Firebase is initialized via
/// `lib/firebase_options.dart`, and falls back to [ApiRepository] (local mock)
/// during pre-setup or unit tests.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final storage = Get.put<LocalStorageService>(
      LocalStorageService(),
      permanent: true,
    );

    Get.lazyPut<IApiClient>(
      () => ApiClient(baseUrl: AppEndpoints.baseUrl),
      fenix: true,
    );

    final mockRepo = ApiRepository(storage: storage);
    final IApiRepository repo = Firebase.apps.isNotEmpty
        ? FirebaseApiRepository(
            firestore: FirebaseFirestore.instance,
            fallbackSeed: mockRepo,
          )
        : mockRepo;

    Get.put<IApiRepository>(repo, permanent: true);

    Get.put<CartController>(
      CartController(storage: storage),
      permanent: true,
    );

    Get.put<StoreShellController>(
      StoreShellController(repository: repo),
      permanent: true,
    );
  }
}
