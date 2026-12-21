import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';

class OrderConfirmationController extends GetxController {
  OrderConfirmationController({required IApiRepository repository})
      : _repo = repository;

  final IApiRepository _repo;
  final StoreShellController _shell = Get.find<StoreShellController>();

  final isLoading = true.obs;
  final Rxn<OrderModel> order = Rxn<OrderModel>();

  @override
  void onInit() {
    super.onInit();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    isLoading.value = true;
    try {
      final arg = Get.arguments;
      if (arg is OrderModel) {
        order.value = arg;
        return;
      }
      final orderNumber = Get.parameters['orderNumber'] ?? '';
      if (orderNumber.isNotEmpty) {
        order.value = await _repo.getOrderByNumber(orderNumber);
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> confirmOnWhatsapp() async {
    final o = order.value;
    if (o == null) return;
    await _shell.launchWhatsapp(
      customMessage:
          'Assalam-o-Alaikum! I just placed order *${o.orderNumber}* for Rs. ${o.total}. Name: ${o.customerName}, City: ${o.city}.',
    );
  }
}
