import 'package:get/get.dart';
import 'package:s_k_collection/src/modules/admin_module/announcements/bindings/admin_announcements_binding.dart';
import 'package:s_k_collection/src/modules/admin_module/announcements/views/admin_announcements_view.dart';
import 'package:s_k_collection/src/modules/admin_module/categories/bindings/admin_categories_binding.dart';
import 'package:s_k_collection/src/modules/admin_module/categories/views/admin_categories_view.dart';
import 'package:s_k_collection/src/modules/admin_module/dashboard/bindings/admin_dashboard_binding.dart';
import 'package:s_k_collection/src/modules/admin_module/dashboard/views/admin_dashboard_view.dart';
import 'package:s_k_collection/src/modules/admin_module/hero_settings/bindings/admin_hero_binding.dart';
import 'package:s_k_collection/src/modules/admin_module/hero_settings/views/admin_hero_view.dart';
import 'package:s_k_collection/src/modules/admin_module/order_detail/bindings/admin_order_detail_binding.dart';
import 'package:s_k_collection/src/modules/admin_module/order_detail/views/admin_order_detail_view.dart';
import 'package:s_k_collection/src/modules/admin_module/orders/bindings/admin_orders_binding.dart';
import 'package:s_k_collection/src/modules/admin_module/orders/views/admin_orders_view.dart';
import 'package:s_k_collection/src/modules/admin_module/products/bindings/admin_products_binding.dart';
import 'package:s_k_collection/src/modules/admin_module/products/views/admin_products_view.dart';
import 'package:s_k_collection/src/modules/storefront_module/cart/bindings/cart_binding.dart';
import 'package:s_k_collection/src/modules/storefront_module/cart/views/cart_view.dart';
import 'package:s_k_collection/src/modules/storefront_module/category/bindings/category_binding.dart';
import 'package:s_k_collection/src/modules/storefront_module/category/views/category_view.dart';
import 'package:s_k_collection/src/modules/storefront_module/checkout/bindings/checkout_binding.dart';
import 'package:s_k_collection/src/modules/storefront_module/checkout/views/checkout_view.dart';
import 'package:s_k_collection/src/modules/storefront_module/home/bindings/home_binding.dart';
import 'package:s_k_collection/src/modules/storefront_module/home/views/home_view.dart';
import 'package:s_k_collection/src/modules/storefront_module/order_confirmation/bindings/order_confirmation_binding.dart';
import 'package:s_k_collection/src/modules/storefront_module/order_confirmation/views/order_confirmation_view.dart';
import 'package:s_k_collection/src/modules/storefront_module/product_detail/bindings/product_detail_binding.dart';
import 'package:s_k_collection/src/modules/storefront_module/product_detail/views/product_detail_view.dart';

/// Clean URL routes for Storefront + Admin Panel (no auth module).
class AppRoutes {
  AppRoutes._();

  // Storefront
  static const String home = '/';
  static const String category = '/category/:slug';
  static const String productDetail = '/products/:slug';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderConfirmation = '/orders/:orderNumber';

  // Admin Panel
  static const String adminDashboard = '/admin';
  static const String adminProducts = '/admin/products';
  static const String adminCategories = '/admin/categories';
  static const String adminOrders = '/admin/orders';
  static const String adminOrderDetail = '/admin/orders/:orderNumber';
  static const String adminAnnouncements = '/admin/announcements';
  static const String adminHero = '/admin/homepage-video';

  static String categoryPath(String slug) => '/category/$slug';
  static String productPath(String slug) => '/products/$slug';
  static String orderPath(String orderNumber) => '/orders/$orderNumber';
  static String adminOrderPath(String orderNumber) =>
      '/admin/orders/$orderNumber';
}

class AppPages {
  AppPages._();

  static const String initial = AppRoutes.home;

  static final List<GetPage<dynamic>> pages = [
    // Storefront pages
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.category,
      page: () => const CategoryView(),
      binding: CategoryBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.productDetail,
      page: () => const ProductDetailView(),
      binding: ProductDetailBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.cart,
      page: () => const CartView(),
      binding: CartBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.checkout,
      page: () => const CheckoutView(),
      binding: CheckoutBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.orderConfirmation,
      page: () => const OrderConfirmationView(),
      binding: OrderConfirmationBinding(),
      transition: Transition.fadeIn,
    ),

    // Admin Panel pages
    GetPage(
      name: AppRoutes.adminDashboard,
      page: () => const AdminDashboardView(),
      binding: AdminDashboardBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.adminProducts,
      page: () => const AdminProductsView(),
      binding: AdminProductsBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.adminCategories,
      page: () => const AdminCategoriesView(),
      binding: AdminCategoriesBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.adminOrders,
      page: () => const AdminOrdersView(),
      binding: AdminOrdersBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.adminOrderDetail,
      page: () => const AdminOrderDetailView(),
      binding: AdminOrderDetailBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.adminAnnouncements,
      page: () => const AdminAnnouncementsView(),
      binding: AdminAnnouncementsBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.adminHero,
      page: () => const AdminHeroView(),
      binding: AdminHeroBinding(),
      transition: Transition.fadeIn,
    ),
  ];
}
