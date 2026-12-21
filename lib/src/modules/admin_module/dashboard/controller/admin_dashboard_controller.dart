import 'package:get/get.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';

class AdminDashboardController extends GetxController {
  AdminDashboardController({required IApiRepository repository})
      : _repo = repository;

  final IApiRepository _repo;

  final isLoading = true.obs;
  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<OrderModel> orders = <OrderModel>[].obs;

  int get totalRevenue => orders
      .where((o) => o.status != 'cancelled')
      .fold(0, (sum, o) => sum + o.total);

  int get pendingOrdersCount => orders
      .where((o) => o.status == 'pending' || o.status == 'confirmed')
      .length;

  int get lowStockCount => products.where((p) => p.stock <= 5).length;

  List<OrderModel> get recentOrders => orders.take(6).toList();
  List<ProductModel> get lowStockProducts =>
      products.where((p) => p.stock <= 5).toList();

  @override
  void onInit() {
    super.onInit();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _repo.getAllProducts(),
        _repo.getCategories(),
        _repo.getAllOrders(),
      ]);
      products.assignAll(results[0] as List<ProductModel>);
      categories.assignAll(results[1] as List<CategoryModel>);
      orders.assignAll(results[2] as List<OrderModel>);
    } finally {
      isLoading.value = false;
    }
  }
}
