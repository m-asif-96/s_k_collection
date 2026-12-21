import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/controllers/cart_controller.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminOrderDetailController extends GetxController {
  AdminOrderDetailController({required IApiRepository repository})
      : _repo = repository;

  final IApiRepository _repo;

  final isLoading = true.obs;
  final Rxn<OrderModel> order = Rxn<OrderModel>();

  @override
  void onInit() {
    super.onInit();
    loadOrder();
  }

  Future<void> loadOrder() async {
    isLoading.value = true;
    try {
      final orderNumber = Get.parameters['orderNumber'] ?? '';
      if (orderNumber.isNotEmpty) {
        order.value = await _repo.getOrderByNumber(orderNumber);
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateStatus(String? status) async {
    final current = order.value;
    if (current == null || status == null) return;
    final updated = await _repo.updateOrderStatus(
      orderNumber: current.orderNumber,
      status: status,
    );
    if (updated != null) {
      order.value = updated;
      CartController.showAppToast('Order status updated to $status');
    }
  }

  Future<void> updatePaymentStatus(String? paymentStatus) async {
    final current = order.value;
    if (current == null || paymentStatus == null) return;
    final updated = await _repo.updateOrderStatus(
      orderNumber: current.orderNumber,
      paymentStatus: paymentStatus,
    );
    if (updated != null) {
      order.value = updated;
      CartController.showAppToast('Payment status updated');
    }
  }

  Future<void> messageCustomerWhatsapp() async {
    final o = order.value;
    if (o == null) return;
    var digits = o.phone.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0')) digits = '92${digits.substring(1)}';
    final msg =
        'Assalam-o-Alaikum ${o.customerName}! Your S&K Collection order ${o.orderNumber} is currently "${o.status}".';
    final uri = Uri.parse(
      'https://wa.me/$digits?text=${Uri.encodeComponent(msg)}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
