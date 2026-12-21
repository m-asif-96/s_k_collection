import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/controllers/cart_controller.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/api_repository.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';

class AdminProductsController extends GetxController {
  AdminProductsController({required IApiRepository repository})
      : _repo = repository;

  final IApiRepository _repo;

  final isLoading = true.obs;
  final searchQuery = ''.obs;
  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;

  List<ProductModel> get filteredProducts {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return products;
    return products
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.sku.toLowerCase().contains(q) ||
              p.categoryName.toLowerCase().contains(q),
        )
        .toList();
  }

  // Form state for add/edit modal
  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final skuCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final salePriceCtrl = TextEditingController();
  final stockCtrl = TextEditingController();
  final fabricCtrl = TextEditingController();
  final piecesCtrl = TextEditingController();
  final descCtrl = TextEditingController();

  final selectedCategoryId = ''.obs;
  final selectedImage = ApiRepository.availableProductImages.first.obs;
  final isNewArrival = true.obs;
  final isFeatured = false.obs;
  ProductModel? editingProduct;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _repo.getAllProducts(),
        _repo.getCategories(),
      ]);
      products.assignAll(results[0] as List<ProductModel>);
      categories.assignAll(results[1] as List<CategoryModel>);
      if (categories.isNotEmpty && selectedCategoryId.value.isEmpty) {
        selectedCategoryId.value = categories.first.id;
      }
    } finally {
      isLoading.value = false;
    }
  }

  void prepareForm([ProductModel? existing]) {
    editingProduct = existing;
    if (existing != null) {
      nameCtrl.text = existing.name;
      skuCtrl.text = existing.sku;
      priceCtrl.text = '${existing.price}';
      salePriceCtrl.text = existing.salePrice?.toString() ?? '';
      stockCtrl.text = '${existing.stock}';
      fabricCtrl.text = existing.fabric;
      piecesCtrl.text = existing.pieces;
      descCtrl.text = existing.description;
      selectedCategoryId.value = existing.categoryId;
      selectedImage.value = existing.image;
      isNewArrival.value = existing.isNewArrival;
      isFeatured.value = existing.isFeatured;
    } else {
      nameCtrl.clear();
      skuCtrl.text = 'SK-NEW-${100 + products.length}';
      priceCtrl.clear();
      salePriceCtrl.clear();
      stockCtrl.text = '10';
      fabricCtrl.text = 'Pure Lawn • Organza Dupatta';
      piecesCtrl.text = '3-Piece Suit';
      descCtrl.clear();
      selectedCategoryId.value =
          categories.isNotEmpty ? categories.first.id : '';
      selectedImage.value = ApiRepository.availableProductImages.first;
      isNewArrival.value = true;
      isFeatured.value = false;
    }
  }

  String _slugify(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
  }

  Future<bool> submitProduct() async {
    if (!(formKey.currentState?.validate() ?? false)) return false;

    final cat = categories.firstWhereOrNull(
          (c) => c.id == selectedCategoryId.value,
        ) ??
        categories.first;

    final price = int.tryParse(priceCtrl.text.trim()) ?? 0;
    final saleRaw = salePriceCtrl.text.trim();
    final salePrice = saleRaw.isEmpty ? null : int.tryParse(saleRaw);
    final stock = int.tryParse(stockCtrl.text.trim()) ?? 0;
    final name = nameCtrl.text.trim();
    final id = editingProduct?.id ?? 'p-${DateTime.now().millisecondsSinceEpoch}';

    final product = ProductModel(
      id: id,
      name: name,
      slug: editingProduct?.slug ?? _slugify(name),
      sku: skuCtrl.text.trim(),
      categoryId: cat.id,
      categoryName: cat.name,
      categorySlug: cat.slug,
      price: price,
      salePrice: salePrice != null && salePrice > 0 && salePrice < price
          ? salePrice
          : null,
      stock: stock,
      image: selectedImage.value,
      gallery: [selectedImage.value],
      description: descCtrl.text.trim(),
      fabric: fabricCtrl.text.trim(),
      pieces: piecesCtrl.text.trim(),
      isNewArrival: isNewArrival.value,
      isFeatured: isFeatured.value,
      rating: editingProduct?.rating ?? 4.9,
      reviewCount: editingProduct?.reviewCount ?? 0,
    );

    await _repo.saveProduct(product);
    await loadData();
    CartController.showAppToast(
      editingProduct == null ? 'Product added to store' : 'Product updated',
    );
    return true;
  }

  Future<void> deleteProduct(ProductModel product) async {
    await _repo.deleteProduct(product.id);
    await loadData();
    CartController.showAppToast('Deleted "${product.name}"');
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    skuCtrl.dispose();
    priceCtrl.dispose();
    salePriceCtrl.dispose();
    stockCtrl.dispose();
    fabricCtrl.dispose();
    piecesCtrl.dispose();
    descCtrl.dispose();
    super.onClose();
  }
}
