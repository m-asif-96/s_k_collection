import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/controllers/cart_controller.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/api_repository.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';

class AdminCategoriesController extends GetxController {
  AdminCategoriesController({required IApiRepository repository})
      : _repo = repository;

  final IApiRepository _repo;

  final isLoading = true.obs;
  final RxList<CategoryModel> categories = <CategoryModel>[].obs;
  final RxList<ProductModel> products = <ProductModel>[].obs;

  final formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final sortCtrl = TextEditingController();
  final selectedImage = ApiRepository.availableProductImages.first.obs;
  final isFeatured = true.obs;
  CategoryModel? editingCategory;

  int productCountFor(String categoryId) =>
      products.where((p) => p.categoryId == categoryId).length;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _repo.getCategories(),
        _repo.getAllProducts(),
      ]);
      categories.assignAll(results[0] as List<CategoryModel>);
      products.assignAll(results[1] as List<ProductModel>);
    } finally {
      isLoading.value = false;
    }
  }

  void prepareForm([CategoryModel? existing]) {
    editingCategory = existing;
    if (existing != null) {
      nameCtrl.text = existing.name;
      descCtrl.text = existing.description;
      sortCtrl.text = '${existing.sortOrder}';
      selectedImage.value = existing.image;
      isFeatured.value = existing.isFeatured;
    } else {
      nameCtrl.clear();
      descCtrl.clear();
      sortCtrl.text = '${categories.length + 1}';
      selectedImage.value = ApiRepository.availableProductImages.first;
      isFeatured.value = true;
    }
  }

  String _slugify(String input) => input
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');

  Future<bool> submitCategory() async {
    if (!(formKey.currentState?.validate() ?? false)) return false;

    final name = nameCtrl.text.trim();
    final cat = CategoryModel(
      id: editingCategory?.id ?? 'cat-${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      slug: editingCategory?.slug ?? _slugify(name),
      image: selectedImage.value,
      description: descCtrl.text.trim(),
      sortOrder: int.tryParse(sortCtrl.text.trim()) ?? categories.length + 1,
      isFeatured: isFeatured.value,
    );

    await _repo.saveCategory(cat);
    await loadData();
    if (Get.isRegistered<StoreShellController>()) {
      await Get.find<StoreShellController>().refreshShellData();
    }
    CartController.showAppToast(
      editingCategory == null ? 'Category added' : 'Category updated',
    );
    return true;
  }

  Future<void> deleteCategory(CategoryModel cat) async {
    await _repo.deleteCategory(cat.id);
    await loadData();
    if (Get.isRegistered<StoreShellController>()) {
      await Get.find<StoreShellController>().refreshShellData();
    }
    CartController.showAppToast('Deleted "${cat.name}"');
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    descCtrl.dispose();
    sortCtrl.dispose();
    super.onClose();
  }
}
