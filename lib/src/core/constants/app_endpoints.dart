/// API endpoint definitions.
/// Currently backed by MockStoreRepository; ready to map to Firebase or REST API.
class AppEndpoints {
  AppEndpoints._();

  static const String baseUrl = '';
  static const String announcements = '/announcements';
  static const String hero = '/hero';
  static const String categories = '/categories';
  static const String products = '/products';
  static const String productDetail = '/products/{slug}';
  static const String recentPurchases = '/recent-purchases';
  static const String orders = '/orders';
  static const String orderDetail = '/orders/{orderNumber}';
}
