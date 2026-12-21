import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';

class HomeController extends GetxController {
  HomeController({required IApiRepository repository}) : _repo = repository;

  final IApiRepository _repo;

  final scrollController = ScrollController();
  final newArrivalsKey = GlobalKey();

  final isLoading = true.obs;
  final isCommunityPaused = false.obs;

  final RxList<ProductModel> newArrivals = <ProductModel>[].obs;
  final RxList<CategoryModel> topCategories = <CategoryModel>[].obs;
  final RxList<ProductModel> featuredProducts = <ProductModel>[].obs;
  final RxList<CustomerReviewModel> stories = <CustomerReviewModel>[].obs;
  final RxList<CustomerReviewModel> reviews = <CustomerReviewModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    if (Get.isRegistered<StoreShellController>()) {
      Get.find<StoreShellController>().activeTab.value = 'home';
    }
    loadHomeData();
  }

  Future<void> loadHomeData() async {
    isLoading.value = true;
    try {
      final results = await Future.wait([
        _repo.getNewArrivals(),
        _repo.getCategories(),
        _repo.getFeaturedProducts(),
        _repo.getCustomerStories(),
        _repo.getCustomerReviews(),
      ]);

      newArrivals.assignAll(results[0] as List<ProductModel>);
      final allCats = results[1] as List<CategoryModel>;
      topCategories.assignAll(
        allCats.where((c) => c.parentId == null && c.isFeatured).toList(),
      );
      featuredProducts.assignAll(results[2] as List<ProductModel>);
      stories.assignAll(results[3] as List<CustomerReviewModel>);
      reviews.assignAll(results[4] as List<CustomerReviewModel>);
    } finally {
      isLoading.value = false;
    }
  }

  void scrollToNewArrivals() {
    final ctx = newArrivalsKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void toggleCommunityPause() {
    isCommunityPaused.value = !isCommunityPaused.value;
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}
