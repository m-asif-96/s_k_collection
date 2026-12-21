import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/api_repository.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';

/// Cloud Firestore implementation of [IApiRepository] for S&K Collection.
///
/// Collections:
/// - `categories` (doc id = category.id)
/// - `products` (doc id = product.id)
/// - `orders` (doc id = order.orderNumber)
/// - `announcements` (doc id = announcement.id)
/// - `settings/hero` (single document)
///
/// On a fresh/empty database, [seedDefaultsIfEmpty] populates initial catalog,
/// categories, announcements, and hero settings automatically once.
class FirebaseApiRepository implements IApiRepository {
  FirebaseApiRepository({
    required FirebaseFirestore firestore,
    required ApiRepository fallbackSeed,
  })  : _db = firestore,
        _seed = fallbackSeed;

  final FirebaseFirestore _db;
  final ApiRepository _seed;

  bool _seedChecked = false;

  CollectionReference<Map<String, dynamic>> get _categoriesCol =>
      _db.collection('categories');
  CollectionReference<Map<String, dynamic>> get _productsCol =>
      _db.collection('products');
  CollectionReference<Map<String, dynamic>> get _ordersCol =>
      _db.collection('orders');
  CollectionReference<Map<String, dynamic>> get _announcementsCol =>
      _db.collection('announcements');
  DocumentReference<Map<String, dynamic>> get _heroDoc =>
      _db.collection('settings').doc('hero');

  /// Seeds default S&K Collection data into Firestore if collections are empty.
  Future<void> seedDefaultsIfEmpty() async {
    if (_seedChecked) return;
    _seedChecked = true;

    try {
      final catsSnap = await _categoriesCol.limit(1).get();
      if (catsSnap.docs.isEmpty) {
        final batch = _db.batch();
        for (final cat in await _seed.getCategories()) {
          batch.set(_categoriesCol.doc(cat.id), cat.toJson());
        }
        await batch.commit();
      }

      final prodsSnap = await _productsCol.limit(1).get();
      if (prodsSnap.docs.isEmpty) {
        final batch = _db.batch();
        for (final p in await _seed.getAllProducts()) {
          batch.set(_productsCol.doc(p.id), p.toJson());
        }
        await batch.commit();
      }

      final annSnap = await _announcementsCol.limit(1).get();
      if (annSnap.docs.isEmpty) {
        final batch = _db.batch();
        for (final a in await _seed.getAnnouncements()) {
          batch.set(_announcementsCol.doc(a.id), a.toJson());
        }
        await batch.commit();
      }

      final heroSnap = await _heroDoc.get();
      if (!heroSnap.exists) {
        await _heroDoc.set((await _seed.getHeroSettings()).toJson());
      }
    } catch (_) {
      // Allow fallback reads to keep storefront resilient if Firestore rules block writes
    }
  }

  // -------------------- Storefront Reads --------------------

  @override
  Future<List<AnnouncementModel>> getAnnouncements() async {
    await seedDefaultsIfEmpty();
    final snap = await _announcementsCol.get();
    if (snap.docs.isEmpty) return _seed.getAnnouncements();
    return snap.docs.map((d) => AnnouncementModel.fromJson(d.data())).toList();
  }

  @override
  Future<HeroSettingModel> getHeroSettings() async {
    await seedDefaultsIfEmpty();
    final doc = await _heroDoc.get();
    final data = doc.data();
    if (data == null) return _seed.getHeroSettings();
    return HeroSettingModel.fromJson(data);
  }

  @override
  Future<List<CategoryModel>> getCategories() async {
    await seedDefaultsIfEmpty();
    final snap = await _categoriesCol.orderBy('sort_order').get();
    if (snap.docs.isEmpty) return _seed.getCategories();
    return snap.docs.map((d) => CategoryModel.fromJson(d.data())).toList();
  }

  @override
  Future<CategoryModel?> getCategoryBySlug(String slug) async {
    final snap =
        await _categoriesCol.where('slug', isEqualTo: slug).limit(1).get();
    if (snap.docs.isEmpty) return null;
    return CategoryModel.fromJson(snap.docs.first.data());
  }

  @override
  Future<List<ProductModel>> getAllProducts() async {
    await seedDefaultsIfEmpty();
    final snap = await _productsCol.get();
    if (snap.docs.isEmpty) return _seed.getAllProducts();
    return snap.docs.map((d) => ProductModel.fromJson(d.data())).toList();
  }

  @override
  Future<List<ProductModel>> getNewArrivals() async {
    final all = await getAllProducts();
    return all.where((p) => p.isNewArrival).toList();
  }

  @override
  Future<List<ProductModel>> getFeaturedProducts() async {
    final all = await getAllProducts();
    return all.where((p) => p.isFeatured).toList();
  }

  @override
  Future<List<ProductModel>> getProductsByCategory(
    String categorySlug, {
    String sort = 'newest',
  }) async {
    final list = await getAllProducts();
    List<ProductModel> results;
    if (categorySlug == 'all') {
      results = List<ProductModel>.from(list);
    } else if (categorySlug == 'new-arrivals') {
      results = list.where((p) => p.isNewArrival).toList();
    } else if (categorySlug == 'sale') {
      results = list.where((p) => p.isOnSale).toList();
    } else {
      results = list.where((p) => p.categorySlug == categorySlug).toList();
    }

    switch (sort) {
      case 'price_asc':
        results.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
        break;
      case 'price_desc':
        results.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
        break;
      case 'newest':
      default:
        break;
    }
    return results;
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    final list = await getAllProducts();
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return list;
    return list.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.categoryName.toLowerCase().contains(q) ||
          p.fabric.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Future<ProductModel?> getProductBySlug(String slug) async {
    final snap =
        await _productsCol.where('slug', isEqualTo: slug).limit(1).get();
    if (snap.docs.isEmpty) return null;
    return ProductModel.fromJson(snap.docs.first.data());
  }

  @override
  Future<List<ProductModel>> getRelatedProducts(ProductModel product) async {
    final list = await getAllProducts();
    final sameCat = list
        .where((p) => p.id != product.id && p.categoryId == product.categoryId)
        .toList();
    final others = list
        .where((p) => p.id != product.id && p.categoryId != product.categoryId)
        .toList();
    return [...sameCat, ...others].take(4).toList();
  }

  @override
  Future<List<RecentPurchaseModel>> getRecentPurchases() async {
    try {
      final snap = await _ordersCol
          .where('purchase_popup_consent', isEqualTo: true)
          .orderBy('created_at', descending: true)
          .limit(5)
          .get();
      if (snap.docs.isNotEmpty) {
        return snap.docs.map((d) {
          final order = OrderModel.fromJson(d.data());
          final firstItem = order.items.first;
          final firstName = order.customerName.split(' ').first;
          return RecentPurchaseModel(
            customerName: firstName,
            city: order.city,
            productName: firstItem.nameSnapshot,
            productSlug: firstItem.nameSnapshot
                .toLowerCase()
                .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
                .replaceAll(RegExp(r'^-|-$'), ''),
            image: firstItem.imageSnapshot,
            timeAgo: 'Just ordered',
          );
        }).toList();
      }
    } catch (_) {
      // Fallback to curated showcase purchases if composite index isn't created yet
    }
    return _seed.getRecentPurchases();
  }

  @override
  Future<List<CustomerReviewModel>> getCustomerStories() =>
      _seed.getCustomerStories();

  @override
  Future<List<CustomerReviewModel>> getCustomerReviews() =>
      _seed.getCustomerReviews();

  // -------------------- Checkout / Orders --------------------

  @override
  Future<OrderModel> placeOrder({
    required String customerName,
    required String email,
    required String phone,
    required String address,
    required String city,
    required String paymentMethod,
    required List<CartItemModel> items,
    required int subtotal,
    required int shippingFee,
    required bool purchasePopupConsent,
    String notes = '',
  }) async {
    final random = Random();
    final orderNumber =
        'SK-${DateTime.now().year}-${1000 + random.nextInt(9000)}';

    final order = OrderModel(
      orderNumber: orderNumber,
      customerName: customerName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      address: address.trim(),
      city: city.trim(),
      paymentMethod: paymentMethod,
      status: 'confirmed',
      paymentStatus:
          paymentMethod == 'cod' ? 'cod_pending' : 'awaiting_payment',
      subtotal: subtotal,
      shippingFee: shippingFee,
      total: subtotal + shippingFee,
      items: items
          .map(
            (e) => OrderItemModel(
              productId: e.product.id,
              nameSnapshot: e.product.name,
              imageSnapshot: e.product.image,
              priceSnapshot: e.product.effectivePrice,
              qty: e.qty,
              size: e.selectedSize,
            ),
          )
          .toList(),
      createdAt: DateTime.now(),
      notes: notes.trim(),
      purchasePopupConsent: purchasePopupConsent,
    );

    await _ordersCol.doc(orderNumber).set(order.toJson());
    return order;
  }

  @override
  Future<OrderModel?> getOrderByNumber(String orderNumber) async {
    final doc = await _ordersCol.doc(orderNumber).get();
    final data = doc.data();
    if (data == null) return null;
    return OrderModel.fromJson(data);
  }

  @override
  Future<List<OrderModel>> getAllOrders() async {
    final snap =
        await _ordersCol.orderBy('created_at', descending: true).get();
    return snap.docs.map((d) => OrderModel.fromJson(d.data())).toList();
  }

  @override
  Future<OrderModel?> updateOrderStatus({
    required String orderNumber,
    String? status,
    String? paymentStatus,
  }) async {
    final updates = <String, dynamic>{};
    if (status != null) updates['status'] = status;
    if (paymentStatus != null) updates['payment_status'] = paymentStatus;
    if (updates.isNotEmpty) {
      await _ordersCol.doc(orderNumber).update(updates);
    }
    return getOrderByNumber(orderNumber);
  }

  // -------------------- Admin CRUD --------------------

  @override
  Future<void> saveProduct(ProductModel product) async {
    await _productsCol.doc(product.id).set(product.toJson());
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _productsCol.doc(productId).delete();
  }

  @override
  Future<void> saveCategory(CategoryModel category) async {
    await _categoriesCol.doc(category.id).set(category.toJson());
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    await _categoriesCol.doc(categoryId).delete();
  }

  @override
  Future<void> saveAnnouncements(List<AnnouncementModel> items) async {
    final existing = await _announcementsCol.get();
    final batch = _db.batch();
    for (final doc in existing.docs) {
      batch.delete(doc.reference);
    }
    for (final item in items) {
      batch.set(_announcementsCol.doc(item.id), item.toJson());
    }
    await batch.commit();
  }

  @override
  Future<void> saveHeroSettings(HeroSettingModel settings) async {
    await _heroDoc.set(settings.toJson());
  }
}
