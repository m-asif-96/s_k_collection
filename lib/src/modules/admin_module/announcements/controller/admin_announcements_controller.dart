import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/controllers/cart_controller.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';

class AdminAnnouncementsController extends GetxController {
  AdminAnnouncementsController({required IApiRepository repository})
      : _repo = repository;

  final IApiRepository _repo;

  final isLoading = true.obs;
  final RxList<AnnouncementModel> items = <AnnouncementModel>[].obs;
  final messageCtrl = TextEditingController();
  final isHot = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadAnnouncements();
  }

  Future<void> loadAnnouncements() async {
    isLoading.value = true;
    try {
      items.assignAll(await _repo.getAnnouncements());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addAnnouncement() async {
    final text = messageCtrl.text.trim();
    if (text.isEmpty) return;
    items.add(
      AnnouncementModel(
        id: 'ann-${DateTime.now().millisecondsSinceEpoch}',
        message: text,
        isHot: isHot.value,
      ),
    );
    messageCtrl.clear();
    isHot.value = false;
    await _persist('Announcement added to storefront bar');
  }

  Future<void> toggleHot(int index) async {
    final item = items[index];
    items[index] = item.copyWith(isHot: !item.isHot);
    await _persist('Announcement updated');
  }

  Future<void> removeAnnouncement(int index) async {
    items.removeAt(index);
    await _persist('Announcement removed');
  }

  Future<void> _persist(String toast) async {
    await _repo.saveAnnouncements(items.toList());
    if (Get.isRegistered<StoreShellController>()) {
      await Get.find<StoreShellController>().refreshShellData();
    }
    CartController.showAppToast(toast);
  }

  @override
  void onClose() {
    messageCtrl.dispose();
    super.onClose();
  }
}
