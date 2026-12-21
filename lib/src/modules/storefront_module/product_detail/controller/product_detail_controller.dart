import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/controllers/cart_controller.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';

class ProductDetailController extends GetxController {
  ProductDetailController({required IApiRepository repository})
      : _repo = repository;

  final IApiRepository _repo;
  final CartController _cart = Get.find<CartController>();
  final StoreShellController _shell = Get.find<StoreShellController>();

  final isLoading = true.obs;
  final Rxn<ProductModel> product = Rxn<ProductModel>();
  final RxList<ProductModel> related = <ProductModel>[].obs;

  final activeImageIndex = 0.obs;
  final selectedSize = 'M'.obs;
  final qty = 1.obs;

  @override
  void onInit() {
    super.onInit();
    final slug = Get.parameters['slug'] ?? '';
    loadProduct(slug);
  }

  Future<void> loadProduct(String slug) async {
    isLoading.value = true;
    activeImageIndex.value = 0;
    qty.value = 1;
    try {
      final found = await _repo.getProductBySlug(slug);
      product.value = found;
      if (found != null) {
        if (found.sizes.isNotEmpty) {
          selectedSize.value = found.sizes.contains('M') ? 'M' : found.sizes.first;
        }
        related.assignAll(await _repo.getRelatedProducts(found));
      }
    } finally {
      isLoading.value = false;
    }
  }

  void selectImage(int index) => activeImageIndex.value = index;

  void selectSize(String size) => selectedSize.value = size;

  void incrementQty() {
    final maxStock = product.value?.stock ?? 1;
    if (qty.value < maxStock) qty.value++;
  }

  void decrementQty() {
    if (qty.value > 1) qty.value--;
  }

  Future<void> addToCart() async {
    final p = product.value;
    if (p == null || !p.inStock) return;
    await _cart.addItem(p, qty: qty.value, size: selectedSize.value);
  }

  Future<void> orderOnWhatsapp() async {
    final p = product.value;
    if (p == null) return;
    await _shell.launchWhatsapp(
      customMessage:
          'Assalam-o-Alaikum! I want to order:\n• ${p.name}\n• SKU: ${p.sku}\n• Size: ${selectedSize.value}\n• Qty: ${qty.value}',
    );
  }
}
