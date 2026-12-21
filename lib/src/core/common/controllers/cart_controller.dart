import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/services/storage/local_storage_service.dart';

/// Permanent global cart controller persisted to SharedPreferences.
class CartController extends GetxController {
  CartController({required this.storage});

  final LocalStorageService storage;

  final RxList<CartItemModel> items = <CartItemModel>[].obs;

  int get totalQty => items.fold(0, (sum, item) => sum + item.qty);
  int get subtotal => items.fold(0, (sum, item) => sum + item.subtotal);
  int get shippingFee => subtotal == 0 || subtotal >= AppConstants.freeShippingThreshold
      ? 0
      : AppConstants.standardShippingFee;
  int get grandTotal => subtotal + shippingFee;
  bool get isEmpty => items.isEmpty;

  @override
  void onInit() {
    super.onInit();
    _loadCart();
  }

  Future<void> _loadCart() async {
    final raw = await storage.readJson(AppConstants.cartStorageKey);
    if (raw is List) {
      final loaded = <CartItemModel>[];
      for (final entry in raw) {
        if (entry is Map<String, dynamic>) {
          try {
            loaded.add(CartItemModel.fromJson(entry));
          } catch (_) {
            // Skip corrupted item
          }
        }
      }
      items.assignAll(loaded);
    }
  }

  Future<void> _persist() async {
    await storage.saveJson(
      AppConstants.cartStorageKey,
      items.map((e) => e.toJson()).toList(),
    );
  }

  Future<void> addItem(
    ProductModel product, {
    int qty = 1,
    String size = 'M',
    bool showToast = true,
  }) async {
    if (!product.inStock) return;
    final idx = items.indexWhere(
      (e) => e.product.id == product.id && e.selectedSize == size,
    );
    if (idx >= 0) {
      final nextQty = (items[idx].qty + qty).clamp(1, product.stock);
      items[idx] = items[idx].copyWith(qty: nextQty);
    } else {
      items.add(
        CartItemModel(
          product: product,
          qty: qty.clamp(1, product.stock),
          selectedSize: size,
        ),
      );
    }
    await _persist();
    if (showToast) {
      showAppToast('Added "${product.name}" ($size) to cart');
    }
  }

  Future<void> increment(String productId, String size) async {
    final idx = items.indexWhere(
      (e) => e.product.id == productId && e.selectedSize == size,
    );
    if (idx < 0) return;
    final item = items[idx];
    if (item.qty >= item.product.stock) {
      showAppToast('Maximum available stock reached (${item.product.stock})');
      return;
    }
    items[idx] = item.copyWith(qty: item.qty + 1);
    await _persist();
  }

  Future<void> decrement(String productId, String size) async {
    final idx = items.indexWhere(
      (e) => e.product.id == productId && e.selectedSize == size,
    );
    if (idx < 0) return;
    final item = items[idx];
    if (item.qty <= 1) {
      items.removeAt(idx);
    } else {
      items[idx] = item.copyWith(qty: item.qty - 1);
    }
    await _persist();
  }

  Future<void> remove(String productId, String size) async {
    items.removeWhere(
      (e) => e.product.id == productId && e.selectedSize == size,
    );
    await _persist();
    showAppToast('Item removed from cart');
  }

  Future<void> clear() async {
    items.clear();
    await storage.remove(AppConstants.cartStorageKey);
  }

  static void showAppToast(String message) {
    Get.rawSnackbar(
      messageText: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      ),
      backgroundColor: AppColors.brand950,
      borderRadius: 99,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
      maxWidth: 420,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(milliseconds: 2200),
      animationDuration: const Duration(milliseconds: 280),
      isDismissible: true,
    );
  }
}
