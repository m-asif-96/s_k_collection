import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';
import 'package:s_k_collection/src/modules/storefront_module/category/controller/category_controller.dart';
import 'package:s_k_collection/src/modules/storefront_module/product_detail/controller/product_detail_controller.dart';
import 'package:url_launcher/url_launcher.dart';

/// Permanent storefront shell controller managing:
/// - Announcement bar items & pause state
/// - Header navigation categories
/// - Global search bar toggle & query
/// - Recent purchase popup rotation
/// - WhatsApp & ShopBot floating panels
class StoreShellController extends GetxController {
  StoreShellController({required IApiRepository repository})
      : _repo = repository;

  final IApiRepository _repo;

  final RxList<AnnouncementModel> announcements = <AnnouncementModel>[].obs;
  final RxList<CategoryModel> navCategories = <CategoryModel>[].obs;
  final RxList<RecentPurchaseModel> recentPurchases =
      <RecentPurchaseModel>[].obs;
  final Rxn<HeroSettingModel> heroSettings = Rxn<HeroSettingModel>();

  final isAnnouncementPaused = false.obs;
  final isSearchOpen = false.obs;
  final activeTab = 'home'.obs;
  final searchController = TextEditingController();
  final RxList<ProductModel> searchResults = <ProductModel>[].obs;

  /// Navigates cleanly between category tabs even when already on `/category/:slug`.
  void openCategory(String slug) {
    activeTab.value = slug;
    final path = AppRoutes.categoryPath(slug);
    if (Get.currentRoute.startsWith('/category/') &&
        Get.isRegistered<CategoryController>()) {
      Get.find<CategoryController>().selectSlug(slug);
      Get.offNamed(path, preventDuplicates: false);
    } else {
      Get.toNamed(path, preventDuplicates: false);
    }
  }

  /// Navigates cleanly to Home and resets the active header tab.
  void openHome() {
    activeTab.value = 'home';
    Get.offAllNamed(AppRoutes.home);
  }

  /// Navigates cleanly to a product detail page even when already on `/products/:slug`.
  void openProduct(String slug) {
    activeTab.value = '';
    final path = AppRoutes.productPath(slug);
    if (Get.currentRoute.startsWith('/products/') &&
        Get.isRegistered<ProductDetailController>()) {
      Get.find<ProductDetailController>().loadProduct(slug);
      Get.offNamed(path, preventDuplicates: false);
    } else {
      Get.toNamed(path, preventDuplicates: false);
    }
  }

  // Recent purchase popup
  final showPurchasePopup = false.obs;
  final currentPurchaseIndex = 0.obs;
  bool _popupDismissed = false;
  Timer? _popupTimer;

  // Floating WhatsApp panel
  final isWhatsappOpen = false.obs;
  final whatsappMsgController = TextEditingController(
    text: 'Assalam-o-Alaikum! I want to inquire about S&K Collection outfits.',
  );

  // Floating ShopBot assistant
  final isBotOpen = false.obs;
  final botInputController = TextEditingController();
  final RxList<ChatMessageModel> botMessages = <ChatMessageModel>[
    const ChatMessageModel(
      text:
          'Assalam-o-Alaikum! Welcome to S&K Collection. How can I help you find your perfect outfit today?',
      isUser: false,
    ),
  ].obs;

  static const List<String> botQuickReplies = [
    'Delivery & COD',
    'Exchange policy',
    'Size guide',
    'Store address',
    'Eid sale',
  ];

  @override
  void onInit() {
    super.onInit();
    _loadShellData();
    _startPurchasePopupCycle();
  }

  /// Re-reads announcements, nav categories, and hero settings after admin edits.
  Future<void> refreshShellData() => _loadShellData();

  Future<void> _loadShellData() async {
    final results = await Future.wait([
      _repo.getAnnouncements(),
      _repo.getCategories(),
      _repo.getRecentPurchases(),
      _repo.getHeroSettings(),
    ]);
    announcements.assignAll(results[0] as List<AnnouncementModel>);
    final allCats = results[1] as List<CategoryModel>;
    navCategories.assignAll(
      allCats.where((c) => c.parentId == null).toList(),
    );
    recentPurchases.assignAll(results[2] as List<RecentPurchaseModel>);
    heroSettings.value = results[3] as HeroSettingModel;
  }

  void toggleAnnouncementPause() {
    isAnnouncementPaused.value = !isAnnouncementPaused.value;
  }

  void toggleSearch() {
    isSearchOpen.value = !isSearchOpen.value;
    if (!isSearchOpen.value) {
      searchController.clear();
      searchResults.clear();
    }
  }

  Future<void> onSearchChanged(String value) async {
    if (value.trim().isEmpty) {
      searchResults.clear();
      return;
    }
    final hits = await _repo.searchProducts(value);
    searchResults.assignAll(hits);
  }

  void _startPurchasePopupCycle() {
    _popupTimer = Timer.periodic(const Duration(seconds: 9), (_) {
      if (_popupDismissed || recentPurchases.isEmpty) return;
      final route = Get.currentRoute;
      if (route.startsWith('/checkout') || route.startsWith('/orders/')) {
        showPurchasePopup.value = false;
        return;
      }
      if (showPurchasePopup.value) {
        showPurchasePopup.value = false;
      } else {
        currentPurchaseIndex.value =
            (currentPurchaseIndex.value + 1) % recentPurchases.length;
        showPurchasePopup.value = true;
      }
    });
  }

  void dismissPurchasePopup() {
    _popupDismissed = true;
    showPurchasePopup.value = false;
  }

  void toggleWhatsapp() {
    isWhatsappOpen.value = !isWhatsappOpen.value;
    if (isWhatsappOpen.value) isBotOpen.value = false;
  }

  void toggleBot() {
    isBotOpen.value = !isBotOpen.value;
    if (isBotOpen.value) isWhatsappOpen.value = false;
  }

  Future<void> launchWhatsapp({String? customMessage, bool manager = false}) async {
    final phone =
        manager ? AppConstants.managerWhatsapp : AppConstants.ceoWhatsapp;
    final msg = (customMessage ?? whatsappMsgController.text).trim();
    final uri = Uri.parse(
      'https://wa.me/$phone?text=${Uri.encodeComponent(msg.isEmpty ? "Assalam-o-Alaikum!" : msg)}',
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> launchEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      path: AppConstants.email,
      queryParameters: {'subject': 'Inquiry — S&K Collection'},
    );
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void sendBotMessage(String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) return;
    botMessages.add(ChatMessageModel(text: text, isUser: true));
    botInputController.clear();

    final reply = _buildBotReply(text.toLowerCase());
    botMessages.add(ChatMessageModel(text: reply, isUser: false));
  }

  String _buildBotReply(String q) {
    if (q.contains('delivery') || q.contains('cod') || q.contains('shipping')) {
      return 'We offer Cash on Delivery across Pakistan! Delivery takes 2–4 working days. Orders above Rs. 5,000 qualify for FREE shipping (otherwise Rs. 250 flat).';
    }
    if (q.contains('exchange') || q.contains('return') || q.contains('refund')) {
      return 'We offer an easy 7-day size exchange on unworn outfits with original tags intact. Message us on WhatsApp (${AppConstants.ceoPhoneDisplay}) with your order number.';
    }
    if (q.contains('size')) {
      return 'Our stitched pret comes in XS (34"), S (36"), M (38"), L (40"), and XL (42"). Need exact measurements? Tap "Chat on WhatsApp" below!';
    }
    if (q.contains('address') || q.contains('location') || q.contains('lahore') || q.contains('store')) {
      return 'Visit our showroom at: ${AppConstants.address}. Open daily for walk-ins!';
    }
    if (q.contains('sale') || q.contains('discount') || q.contains('eid')) {
      return 'Our Eid & Summer Edit is LIVE with up to 50% off selected embroidered lawn, silk formals & pret outfits!';
    }
    return 'Thanks for reaching out! For custom sizing or urgent orders, please message Saeed Ahmad (${AppConstants.ceoPhoneDisplay}) or AD Chishtti (${AppConstants.managerPhoneDisplay}) on WhatsApp.';
  }

  @override
  void onClose() {
    _popupTimer?.cancel();
    searchController.dispose();
    whatsappMsgController.dispose();
    botInputController.dispose();
    super.onClose();
  }
}
