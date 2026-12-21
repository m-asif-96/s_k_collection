import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';

class CategoryController extends GetxController {
  CategoryController({required IApiRepository repository}) : _repo = repository;

  final IApiRepository _repo;

  final isLoading = true.obs;
  final currentSlug = 'all'.obs;
  final sortBy = 'newest'.obs;

  final Rxn<CategoryModel> category = Rxn<CategoryModel>();
  final Rxn<CategoryModel> parentCategory = Rxn<CategoryModel>();
  final RxList<CategoryModel> subCategories = <CategoryModel>[].obs;
  final RxList<ProductModel> products = <ProductModel>[].obs;

  String get displayTitle {
    switch (currentSlug.value) {
      case 'all':
        return 'All Collection';
      case 'new-arrivals':
        return 'New Arrivals';
      case 'sale':
        return 'Sale Edit — Up to 50% Off';
      default:
        return category.value?.name ?? 'Collection';
    }
  }

  String get displayDescription {
    switch (currentSlug.value) {
      case 'all':
        return 'Explore our complete collection of embroidered lawn, silk formals, luxury pret and festive couture.';
      case 'new-arrivals':
        return 'Fresh seasonal edits thoughtfully curated for everyday grace and festive celebrations.';
      case 'sale':
        return 'Limited-time seasonal savings across selected S&K Collection ensembles.';
      default:
        return category.value?.description ?? '';
    }
  }

  @override
  void onInit() {
    super.onInit();
    currentSlug.value = Get.parameters['slug'] ?? 'all';
    if (Get.isRegistered<StoreShellController>()) {
      Get.find<StoreShellController>().activeTab.value = currentSlug.value;
    }
    loadCategory();
  }

  Future<void> loadCategory() async {
    isLoading.value = true;
    try {
      final slug = currentSlug.value;
      final allCategories = await _repo.getCategories();

      if (slug == 'all' || slug == 'new-arrivals' || slug == 'sale') {
        category.value = null;
        parentCategory.value = null;
        subCategories.assignAll(
          allCategories.where((c) => c.parentId == null).toList(),
        );
      } else {
        final matched = await _repo.getCategoryBySlug(slug);
        category.value = matched;
        if (matched?.parentId != null) {
          parentCategory.value = allCategories.firstWhereOrNull(
            (c) => c.id == matched!.parentId,
          );
          subCategories.assignAll(
            allCategories
                .where((c) => c.parentId == matched!.parentId)
                .toList(),
          );
        } else {
          parentCategory.value = null;
          subCategories.assignAll(
            matched == null
                ? []
                : allCategories.where((c) => c.parentId == matched.id).toList(),
          );
        }
      }

      final items = await _repo.getProductsByCategory(
        slug,
        sort: sortBy.value,
      );
      products.assignAll(items);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> changeSort(String? nextSort) async {
    if (nextSort == null || nextSort == sortBy.value) return;
    sortBy.value = nextSort;
    final items = await _repo.getProductsByCategory(
      currentSlug.value,
      sort: nextSort,
    );
    products.assignAll(items);
  }

  Future<void> selectSlug(String slug) async {
    currentSlug.value = slug;
    if (Get.isRegistered<StoreShellController>()) {
      Get.find<StoreShellController>().activeTab.value = slug;
    }
    await loadCategory();
  }
}
