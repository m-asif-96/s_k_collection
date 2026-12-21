import 'package:s_k_collection/src/core/models/store_models.dart';

/// Repository abstraction consumed by all GetX storefront & admin controllers.
/// Swap [ApiRepository] with a Firebase implementation later
/// without changing any controller or view.
abstract class IApiRepository {
  // Storefront reads
  Future<List<AnnouncementModel>> getAnnouncements();
  Future<HeroSettingModel> getHeroSettings();
  Future<List<CategoryModel>> getCategories();
  Future<CategoryModel?> getCategoryBySlug(String slug);
  Future<List<ProductModel>> getAllProducts();
  Future<List<ProductModel>> getNewArrivals();
  Future<List<ProductModel>> getFeaturedProducts();
  Future<List<ProductModel>> getProductsByCategory(
    String categorySlug, {
    String sort = 'newest',
  });
  Future<List<ProductModel>> searchProducts(String query);
  Future<ProductModel?> getProductBySlug(String slug);
  Future<List<ProductModel>> getRelatedProducts(ProductModel product);
  Future<List<RecentPurchaseModel>> getRecentPurchases();
  Future<List<CustomerReviewModel>> getCustomerStories();
  Future<List<CustomerReviewModel>> getCustomerReviews();

  // Checkout / Orders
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
  });
  Future<OrderModel?> getOrderByNumber(String orderNumber);
  Future<List<OrderModel>> getAllOrders();
  Future<OrderModel?> updateOrderStatus({
    required String orderNumber,
    String? status,
    String? paymentStatus,
  });

  // Admin CRUD
  Future<void> saveProduct(ProductModel product);
  Future<void> deleteProduct(String productId);
  Future<void> saveCategory(CategoryModel category);
  Future<void> deleteCategory(String categoryId);
  Future<void> saveAnnouncements(List<AnnouncementModel> items);
  Future<void> saveHeroSettings(HeroSettingModel settings);
}
