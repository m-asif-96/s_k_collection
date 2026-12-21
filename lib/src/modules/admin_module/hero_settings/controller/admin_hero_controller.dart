import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/controllers/cart_controller.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';

class AdminHeroController extends GetxController {
  AdminHeroController({required IApiRepository repository})
      : _repo = repository;

  final IApiRepository _repo;

  final isLoading = true.obs;
  final isSaving = false.obs;

  final eyebrowCtrl = TextEditingController();
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final ctaCtrl = TextEditingController();
  final videoUrlCtrl = TextEditingController();

  final videoEnabled = false.obs;
  final bannerHeight = 540.0.obs;
  final posterAsset = 'assets/images/hero_banner.jpg'.obs;

  @override
  void onInit() {
    super.onInit();
    loadHero();
  }

  Future<void> loadHero() async {
    isLoading.value = true;
    try {
      final h = await _repo.getHeroSettings();
      eyebrowCtrl.text = h.eyebrow;
      titleCtrl.text = h.title;
      descCtrl.text = h.description;
      ctaCtrl.text = h.ctaLabel;
      videoUrlCtrl.text = h.videoUrl;
      videoEnabled.value = h.videoEnabled;
      bannerHeight.value = h.height.clamp(380.0, 720.0);
      posterAsset.value = h.posterAsset;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> save() async {
    isSaving.value = true;
    try {
      final updated = HeroSettingModel(
        eyebrow: eyebrowCtrl.text.trim(),
        title: titleCtrl.text.trim(),
        description: descCtrl.text.trim(),
        ctaLabel: ctaCtrl.text.trim(),
        posterAsset: posterAsset.value,
        videoUrl: videoUrlCtrl.text.trim(),
        videoEnabled: videoEnabled.value,
        height: bannerHeight.value,
      );
      await _repo.saveHeroSettings(updated);
      if (Get.isRegistered<StoreShellController>()) {
        await Get.find<StoreShellController>().refreshShellData();
      }
      CartController.showAppToast('Homepage hero settings saved');
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    eyebrowCtrl.dispose();
    titleCtrl.dispose();
    descCtrl.dispose();
    ctaCtrl.dispose();
    videoUrlCtrl.dispose();
    super.onClose();
  }
}
