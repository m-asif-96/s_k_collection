import 'package:get/get.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';

class AdminOrdersController extends GetxController {
  AdminOrdersController({required IApiRepository repository})
      : _repo = repository;

  final IApiRepository _repo;

  final isLoading = true.obs;
  final searchQuery = ''.obs;
  final statusFilter = 'all'.obs;
  final RxList<OrderModel> orders = <OrderModel>[].obs;

  List<OrderModel> get filteredOrders {
    final q = searchQuery.value.trim().toLowerCase();
    final filter = statusFilter.value;
    return orders.where((o) {
      final matchesStatus = filter == 'all' || o.status == filter;
      final matchesQuery = q.isEmpty ||
          o.orderNumber.toLowerCase().contains(q) ||
          o.customerName.toLowerCase().contains(q) ||
          o.city.toLowerCase().contains(q) ||
          o.phone.toLowerCase().contains(q);
      return matchesStatus && matchesQuery;
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  Future<void> loadOrders() async {
    isLoading.value = true;
    try {
      orders.assignAll(await _repo.getAllOrders());
    } finally {
      isLoading.value = false;
    }
  }
}
