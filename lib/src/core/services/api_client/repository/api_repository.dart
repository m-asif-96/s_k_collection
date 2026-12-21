import 'dart:math';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/i_api_repository.dart';
import 'package:s_k_collection/src/core/services/storage/local_storage_service.dart';

/// Local mock implementation of [IApiRepository] with distinct outfits per
/// category tab AND full SharedPreferences-persisted Admin CRUD.
///
/// Changes made in the Admin Panel reflect immediately on the Storefront.
/// Swap this class with a Firebase implementation later in `InitialBinding`.
class ApiRepository implements IApiRepository {
  ApiRepository({required this.storage});

  final LocalStorageService storage;

  // Storage keys for admin-editable collections
  static const String _productsKey = 'sk_collection_products_v1';
  static const String _categoriesKey = 'sk_collection_categories_v1';
  static const String _announcementsKey = 'sk_collection_announcements_v1';
  static const String _heroKey = 'sk_collection_hero_v1';

  // Available local outfit assets
  static const String _imgIvory = 'assets/images/prod_ivory_lawn.jpg';
  static const String _imgSage = 'assets/images/prod_sage_silk.jpg';
  static const String _imgBlack = 'assets/images/prod_black_velvet.jpg';
  static const String _imgButter = 'assets/images/prod_butter_coord.jpg';
  static const String _imgAbayaMidnight = 'assets/images/prod_abaya_midnight.jpg';
  static const String _imgAbayaOnyx = 'assets/images/prod_abaya_onyx.jpg';
  static const String _imgHero = 'assets/images/hero_banner.jpg';

  static const List<String> availableProductImages = [
    _imgIvory,
    _imgButter,
    _imgSage,
    _imgBlack,
    _imgAbayaMidnight,
    _imgAbayaOnyx,
  ];

  // In-memory working copies (hydrated lazily from storage or defaults)
  List<AnnouncementModel>? _announcementsCache;
  HeroSettingModel? _heroCache;
  List<CategoryModel>? _categoriesCache;
  List<ProductModel>? _productsCache;

  static const List<AnnouncementModel> _defaultAnnouncements = [
    AnnouncementModel(
      id: 'a1',
      message: 'Eid & Summer Edit Live — Up to 50% Off Selected Pret',
      isHot: true,
    ),
    AnnouncementModel(
      id: 'a2',
      message: 'Free Nationwide Delivery on Orders Above Rs. 5,000',
    ),
    AnnouncementModel(
      id: 'a3',
      message: 'Cash on Delivery Available Across Pakistan • 7-Day Size Exchange',
    ),
    AnnouncementModel(
      id: 'a4',
      message: 'Visit Us: Ferozepur Road, Lahore • WhatsApp 0300-4632968',
    ),
  ];

  static const HeroSettingModel _defaultHero = HeroSettingModel(
    eyebrow: AppConstants.heroEyebrow,
    title: AppConstants.heroTitle,
    description: AppConstants.heroDescription,
    ctaLabel: AppConstants.heroCta,
    posterAsset: AppConstants.heroBannerAsset,
    videoUrl: '',
    videoEnabled: false,
    height: 540,
  );

  static const List<CategoryModel> _defaultCategories = [
    CategoryModel(
      id: 'cat-lawn',
      name: 'Embroidered Lawn',
      slug: 'embroidered-lawn',
      image: _imgIvory,
      description:
          'Breathable summer lawn 3-piece ensembles with fine threadwork and organza dupattas.',
      sortOrder: 1,
      isFeatured: true,
    ),
    CategoryModel(
      id: 'cat-pret',
      name: 'Luxury Pret',
      slug: 'luxury-pret',
      image: _imgButter,
      description:
          'Effortless ready-to-wear silhouettes crafted for daytime brunches and everyday grace.',
      sortOrder: 2,
      isFeatured: true,
    ),
    CategoryModel(
      id: 'cat-silk',
      name: 'Silk & Formals',
      slug: 'silk-formals',
      image: _imgSage,
      description:
          'Lustrous raw silk and embroidered formal sets for dinners and intimate gatherings.',
      sortOrder: 3,
      isFeatured: true,
    ),
    CategoryModel(
      id: 'cat-festive',
      name: 'Festive & Velvet',
      slug: 'festive-velvet',
      image: _imgBlack,
      description:
          'Statement heirloom pieces featuring antique gold zardozi and scalloped dupattas.',
      sortOrder: 4,
      isFeatured: true,
    ),
    CategoryModel(
      id: 'cat-abayas',
      name: 'Modest & Abayas',
      slug: 'modest-abayas',
      image: _imgAbayaMidnight,
      description:
          'Elegant open-front and silk modest abayas finished with hand-placed crystal beading.',
      sortOrder: 5,
      isFeatured: false,
    ),
  ];

  static const List<ProductModel> _defaultProducts = [
    ProductModel(
      id: 'p1',
      name: 'Noor Ivory Embroidered Lawn Suit',
      slug: 'noor-ivory-embroidered-lawn-suit',
      sku: 'SK-LWN-101',
      categoryId: 'cat-lawn',
      categoryName: 'Embroidered Lawn',
      categorySlug: 'embroidered-lawn',
      price: 6850,
      salePrice: 5490,
      stock: 18,
      image: _imgIvory,
      gallery: [_imgIvory, _imgHero],
      description:
          'A timeless ivory cream 3-piece lawn ensemble adorned with delicate champagne-gold floral embroidery along the neckline and daman. Finished with a breezy scalloped organza dupatta and dyed cambric trousers.',
      fabric: 'Pure Swiss Lawn • Organza Dupatta',
      pieces: '3-Piece (Shirt, Trouser & Dupatta)',
      isNewArrival: true,
      isFeatured: false,
      rating: 4.9,
      reviewCount: 46,
    ),
    ProductModel(
      id: 'p2',
      name: 'Ayla Butter Cream Cotton Co-ord',
      slug: 'ayla-butter-cream-cotton-coord',
      sku: 'SK-PRT-412',
      categoryId: 'cat-pret',
      categoryName: 'Luxury Pret',
      categorySlug: 'luxury-pret',
      price: 4800,
      salePrice: 3650,
      stock: 25,
      image: _imgButter,
      gallery: [_imgButter, _imgHero],
      description:
          'Breezy butter-cream cotton lawn 2-piece co-ord detailed with tonal botanical prints, pintuck pleats, and delicate ivory lace edging. Effortlessly polished for summer days.',
      fabric: 'Premium Combed Cotton Lawn',
      pieces: '2-Piece (Shirt & Wide-Leg Trouser)',
      isNewArrival: true,
      isFeatured: false,
      rating: 4.8,
      reviewCount: 39,
    ),
    ProductModel(
      id: 'p3',
      name: 'Sana Onyx Beaded Open Abaya',
      slug: 'sana-onyx-beaded-open-abaya',
      sku: 'SK-ABY-502',
      categoryId: 'cat-abayas',
      categoryName: 'Modest & Abayas',
      categorySlug: 'modest-abayas',
      price: 9200,
      salePrice: 7450,
      stock: 14,
      image: _imgAbayaOnyx,
      gallery: [_imgAbayaOnyx, _imgAbayaMidnight],
      description:
          'Flowing jet-black crepe open abaya paired with a matching inner dress. Finished with subtle metallic beadwork along the hem for refined evening modesty.',
      fabric: 'Korean Nida Crepe • Hand Beadwork',
      pieces: '2-Piece (Outer Abaya & Inner Dress)',
      isNewArrival: true,
      isFeatured: false,
      rating: 4.9,
      reviewCount: 28,
    ),
    ProductModel(
      id: 'p4',
      name: 'Zara Sage Raw Silk Formal Set',
      slug: 'zara-sage-raw-silk-formal-set',
      sku: 'SK-SLK-204',
      categoryId: 'cat-silk',
      categoryName: 'Silk & Formals',
      categorySlug: 'silk-formals',
      price: 11500,
      salePrice: null,
      stock: 4,
      image: _imgSage,
      gallery: [_imgSage, _imgHero],
      description:
          'Refined sage-emerald raw silk kurta paired with straight tailored trousers and a gold-bordered organza dupatta. Subtle zari accents along the cuffs make it ideal for dholkis and evening dinners.',
      fabric: 'Pure Raw Silk • Zari Border Dupatta',
      pieces: '3-Piece Stitched Pret',
      isNewArrival: false,
      isFeatured: true,
      rating: 5.0,
      reviewCount: 31,
    ),
    ProductModel(
      id: 'p5',
      name: 'Maham Midnight Velvet Ensemble',
      slug: 'maham-midnight-velvet-ensemble',
      sku: 'SK-VLV-309',
      categoryId: 'cat-festive',
      categoryName: 'Festive & Velvet',
      categorySlug: 'festive-velvet',
      price: 18500,
      salePrice: 14900,
      stock: 3,
      image: _imgBlack,
      gallery: [_imgBlack, _imgHero],
      description:
          'Opulent jet-black micro velvet shalwar kameez exquisitely detailed with antique gold zardozi embroidery on the neckline, sleeves, and hem. Paired with a sheer embroidered black organza dupatta.',
      fabric: 'Micro Velvet 9000 • Organza Dupatta',
      pieces: '3-Piece Festive Heirloom',
      isNewArrival: false,
      isFeatured: true,
      rating: 4.9,
      reviewCount: 54,
    ),
    ProductModel(
      id: 'p6',
      name: 'Ayesha Midnight Embroidered Silk Abaya',
      slug: 'ayesha-midnight-embroidered-silk-abaya',
      sku: 'SK-ABY-501',
      categoryId: 'cat-abayas',
      categoryName: 'Modest & Abayas',
      categorySlug: 'modest-abayas',
      price: 10800,
      salePrice: null,
      stock: 10,
      image: _imgAbayaMidnight,
      gallery: [_imgAbayaMidnight, _imgAbayaOnyx],
      description:
          'Lustrous slate-midnight satin silk wrap abaya accented with tonal jacquard front panel and delicate crystal floral appliqué. Designed for timeless modest elegance.',
      fabric: 'Soft Satin Silk • Jacquard Panel',
      pieces: '2-Piece (Wrap Abaya & Inner Slip)',
      isNewArrival: false,
      isFeatured: true,
      rating: 5.0,
      reviewCount: 24,
    ),
  ];

  // Sample orders seeded when storage is empty so Admin Dashboard looks realistic
  List<OrderModel> _seedOrders() => [
        OrderModel(
          orderNumber: 'SK-2026-1042',
          customerName: 'Ayesha Khan',
          email: 'ayesha.k@example.com',
          phone: '0301-4455667',
          address: 'House 14, Block C, Model Town',
          city: 'Lahore',
          paymentMethod: 'cod',
          status: 'confirmed',
          paymentStatus: 'cod_pending',
          subtotal: 5490,
          shippingFee: 0,
          total: 5490,
          items: const [
            OrderItemModel(
              productId: 'p1',
              nameSnapshot: 'Noor Ivory Embroidered Lawn Suit',
              imageSnapshot: _imgIvory,
              priceSnapshot: 5490,
              qty: 1,
              size: 'M',
            ),
          ],
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        ),
        OrderModel(
          orderNumber: 'SK-2026-1039',
          customerName: 'Sadia Tariq',
          email: 'sadia.t@example.com',
          phone: '0321-7788990',
          address: 'Street 9, Sector F-10/2',
          city: 'Islamabad',
          paymentMethod: 'cod',
          status: 'shipped',
          paymentStatus: 'cod_pending',
          subtotal: 14900,
          shippingFee: 0,
          total: 14900,
          items: const [
            OrderItemModel(
              productId: 'p5',
              nameSnapshot: 'Maham Midnight Velvet Ensemble',
              imageSnapshot: _imgBlack,
              priceSnapshot: 14900,
              qty: 1,
              size: 'L',
            ),
          ],
          createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 4)),
        ),
        OrderModel(
          orderNumber: 'SK-2026-1035',
          customerName: 'Hira Mahmood',
          email: 'hira.m@example.com',
          phone: '0333-1122334',
          address: 'Flat 6B, Clifton Block 5',
          city: 'Karachi',
          paymentMethod: 'card',
          status: 'delivered',
          paymentStatus: 'paid',
          subtotal: 11100,
          shippingFee: 0,
          total: 11100,
          items: const [
            OrderItemModel(
              productId: 'p2',
              nameSnapshot: 'Ayla Butter Cream Cotton Co-ord',
              imageSnapshot: _imgButter,
              priceSnapshot: 3650,
              qty: 1,
              size: 'S',
            ),
            OrderItemModel(
              productId: 'p3',
              nameSnapshot: 'Sana Onyx Beaded Open Abaya',
              imageSnapshot: _imgAbayaOnyx,
              priceSnapshot: 7450,
              qty: 1,
              size: 'M',
            ),
          ],
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
        ),
      ];

  static const List<RecentPurchaseModel> _recentPurchases = [
    RecentPurchaseModel(
      customerName: 'Ayesha',
      city: 'Lahore',
      productName: 'Noor Ivory Embroidered Lawn Suit',
      productSlug: 'noor-ivory-embroidered-lawn-suit',
      image: _imgIvory,
      timeAgo: '4 mins ago',
    ),
    RecentPurchaseModel(
      customerName: 'Hina',
      city: 'Karachi',
      productName: 'Zara Sage Raw Silk Formal Set',
      productSlug: 'zara-sage-raw-silk-formal-set',
      image: _imgSage,
      timeAgo: '11 mins ago',
    ),
    RecentPurchaseModel(
      customerName: 'Fatima',
      city: 'Islamabad',
      productName: 'Maham Midnight Velvet Ensemble',
      productSlug: 'maham-midnight-velvet-ensemble',
      image: _imgBlack,
      timeAgo: '19 mins ago',
    ),
    RecentPurchaseModel(
      customerName: 'Zainab',
      city: 'Faisalabad',
      productName: 'Ayla Butter Cream Cotton Co-ord',
      productSlug: 'ayla-butter-cream-cotton-coord',
      image: _imgButter,
      timeAgo: '28 mins ago',
    ),
  ];

  static const List<CustomerReviewModel> _stories = [
    CustomerReviewModel(
      id: 'st1',
      customerName: 'Ayesha Khan',
      city: 'Lahore',
      initials: 'AK',
      title: 'Exceeded every expectation',
      body:
          'I ordered the Noor Ivory Lawn suit for an Eid brunch and everyone asked where it was from. The organza dupatta embroidery looks boutique-level couture.',
      productName: 'Noor Ivory Embroidered Lawn Suit',
      productImage: _imgIvory,
      rating: 5,
      isStory: true,
    ),
    CustomerReviewModel(
      id: 'st2',
      customerName: 'Sadia Tariq',
      city: 'Islamabad',
      initials: 'ST',
      title: 'Flawless velvet finishing',
      body:
          'The Maham Velvet ensemble arrived neatly packed in just two days. Gold zardozi detailing is even richer in person than in photos.',
      productName: 'Maham Midnight Velvet Ensemble',
      productImage: _imgBlack,
      rating: 5,
      isStory: true,
    ),
    CustomerReviewModel(
      id: 'st3',
      customerName: 'Hira Mahmood',
      city: 'Karachi',
      initials: 'HM',
      title: 'Softest summer fabric',
      body:
          'The butter-cream co-ord is so breathable in Karachi heat yet looks polished enough for meetings and evening coffee.',
      productName: 'Ayla Butter Cream Cotton Co-ord',
      productImage: _imgButter,
      rating: 5,
      isStory: true,
    ),
    CustomerReviewModel(
      id: 'st4',
      customerName: 'Mariam Nadeem',
      city: 'Multan',
      initials: 'MN',
      title: 'Graceful modest abayas',
      body:
          'The midnight silk abaya drape is stunning. Customer service on WhatsApp helped me pick the exact length before dispatching.',
      productName: 'Ayesha Midnight Embroidered Silk Abaya',
      productImage: _imgAbayaMidnight,
      rating: 5,
      isStory: true,
    ),
  ];

  static const List<CustomerReviewModel> _reviews = [
    CustomerReviewModel(
      id: 'rv1',
      customerName: 'Nadia R.',
      city: 'Lahore',
      initials: 'NR',
      title: 'Fast COD & genuine fabric',
      body:
          'Ordered on Tuesday evening and received Wednesday afternoon in Lahore. Neat finishing and exact colors shown.',
      productName: 'Noor Ivory Lawn Suit',
      productImage: _imgIvory,
      rating: 5,
    ),
    CustomerReviewModel(
      id: 'rv2',
      customerName: 'Komal S.',
      city: 'Rawalpindi',
      initials: 'KS',
      title: 'Got so many compliments',
      body:
          'Wore the Sage Raw Silk formal set to a family dholki. Looked so graceful and classy without being overly heavy.',
      productName: 'Zara Sage Raw Silk Set',
      productImage: _imgSage,
      rating: 5,
    ),
    CustomerReviewModel(
      id: 'rv3',
      customerName: 'Amna B.',
      city: 'Faisalabad',
      initials: 'AB',
      title: 'Worth every rupee',
      body:
          'Honestly surprised by the embroidery density on the velvet suit at this price point. Definitely ordering again.',
      productName: 'Maham Midnight Velvet',
      productImage: _imgBlack,
      rating: 5,
    ),
    CustomerReviewModel(
      id: 'rv4',
      customerName: 'Sana F.',
      city: 'Karachi',
      initials: 'SF',
      title: 'Beautiful crystal detailing',
      body:
          'The Onyx open abaya is super chic and lightweight. Truly Fashion, Style & Quality from S&K Collection.',
      productName: 'Sana Onyx Beaded Open Abaya',
      productImage: _imgAbayaOnyx,
      rating: 5,
    ),
  ];

  Future<List<AnnouncementModel>> _ensureAnnouncements() async {
    if (_announcementsCache != null) return _announcementsCache!;
    final raw = await storage.readJson(_announcementsKey);
    if (raw is List) {
      _announcementsCache = raw
          .whereType<Map<String, dynamic>>()
          .map(AnnouncementModel.fromJson)
          .toList();
    } else {
      _announcementsCache = List<AnnouncementModel>.from(_defaultAnnouncements);
    }
    return _announcementsCache!;
  }

  Future<HeroSettingModel> _ensureHero() async {
    if (_heroCache != null) return _heroCache!;
    final raw = await storage.readJson(_heroKey);
    if (raw is Map<String, dynamic>) {
      _heroCache = HeroSettingModel.fromJson(raw);
    } else {
      _heroCache = _defaultHero;
    }
    return _heroCache!;
  }

  Future<List<CategoryModel>> _ensureCategories() async {
    if (_categoriesCache != null) return _categoriesCache!;
    final raw = await storage.readJson(_categoriesKey);
    if (raw is List) {
      _categoriesCache = raw
          .whereType<Map<String, dynamic>>()
          .map(CategoryModel.fromJson)
          .toList();
    } else {
      _categoriesCache = List<CategoryModel>.from(_defaultCategories);
    }
    _categoriesCache!.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return _categoriesCache!;
  }

  Future<List<ProductModel>> _ensureProducts() async {
    if (_productsCache != null) return _productsCache!;
    final raw = await storage.readJson(_productsKey);
    if (raw is List) {
      _productsCache = raw
          .whereType<Map<String, dynamic>>()
          .map(ProductModel.fromJson)
          .toList();
    } else {
      _productsCache = List<ProductModel>.from(_defaultProducts);
    }
    return _productsCache!;
  }

  // -------------------- Storefront Reads --------------------

  @override
  Future<List<AnnouncementModel>> getAnnouncements() async =>
      List<AnnouncementModel>.from(await _ensureAnnouncements());

  @override
  Future<HeroSettingModel> getHeroSettings() => _ensureHero();

  @override
  Future<List<CategoryModel>> getCategories() async =>
      List<CategoryModel>.from(await _ensureCategories());

  @override
  Future<CategoryModel?> getCategoryBySlug(String slug) async {
    final list = await _ensureCategories();
    for (final cat in list) {
      if (cat.slug == slug) return cat;
    }
    return null;
  }

  @override
  Future<List<ProductModel>> getAllProducts() async =>
      List<ProductModel>.from(await _ensureProducts());

  @override
  Future<List<ProductModel>> getNewArrivals() async {
    final list = await _ensureProducts();
    return list.where((p) => p.isNewArrival).toList();
  }

  @override
  Future<List<ProductModel>> getFeaturedProducts() async {
    final list = await _ensureProducts();
    return list.where((p) => p.isFeatured).toList();
  }

  @override
  Future<List<ProductModel>> getProductsByCategory(
    String categorySlug, {
    String sort = 'newest',
  }) async {
    final list = await _ensureProducts();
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
    final list = await _ensureProducts();
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return List<ProductModel>.from(list);
    return list.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.categoryName.toLowerCase().contains(q) ||
          p.fabric.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Future<ProductModel?> getProductBySlug(String slug) async {
    final list = await _ensureProducts();
    for (final p in list) {
      if (p.slug == slug) return p;
    }
    return null;
  }

  @override
  Future<List<ProductModel>> getRelatedProducts(ProductModel product) async {
    final list = await _ensureProducts();
    final sameCat = list
        .where((p) => p.id != product.id && p.categoryId == product.categoryId)
        .toList();
    final others = list
        .where((p) => p.id != product.id && p.categoryId != product.categoryId)
        .toList();
    return [...sameCat, ...others].take(4).toList();
  }

  @override
  Future<List<RecentPurchaseModel>> getRecentPurchases() async =>
      _recentPurchases;

  @override
  Future<List<CustomerReviewModel>> getCustomerStories() async => _stories;

  @override
  Future<List<CustomerReviewModel>> getCustomerReviews() async => _reviews;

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
    await Future<void>.delayed(const Duration(milliseconds: 500));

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

    final stored = await _readStoredOrders();
    stored[order.orderNumber] = order.toJson();
    await storage.saveJson(AppConstants.ordersStorageKey, stored);

    return order;
  }

  @override
  Future<OrderModel?> getOrderByNumber(String orderNumber) async {
    final stored = await _readStoredOrders();
    final json = stored[orderNumber];
    if (json is Map<String, dynamic>) {
      return OrderModel.fromJson(json);
    }
    return null;
  }

  @override
  Future<List<OrderModel>> getAllOrders() async {
    final stored = await _readStoredOrders();
    final list = stored.values
        .whereType<Map<String, dynamic>>()
        .map(OrderModel.fromJson)
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Future<OrderModel?> updateOrderStatus({
    required String orderNumber,
    String? status,
    String? paymentStatus,
  }) async {
    final stored = await _readStoredOrders();
    final raw = stored[orderNumber];
    if (raw is! Map<String, dynamic>) return null;
    final updated = OrderModel.fromJson(raw).copyWith(
      status: status,
      paymentStatus: paymentStatus,
    );
    stored[orderNumber] = updated.toJson();
    await storage.saveJson(AppConstants.ordersStorageKey, stored);
    return updated;
  }

  Future<Map<String, dynamic>> _readStoredOrders() async {
    final raw = await storage.readJson(AppConstants.ordersStorageKey);
    if (raw is Map<String, dynamic> && raw.isNotEmpty) {
      return Map<String, dynamic>.from(raw);
    }
    final seeded = <String, dynamic>{};
    for (final o in _seedOrders()) {
      seeded[o.orderNumber] = o.toJson();
    }
    await storage.saveJson(AppConstants.ordersStorageKey, seeded);
    return seeded;
  }

  // -------------------- Admin CRUD --------------------

  @override
  Future<void> saveProduct(ProductModel product) async {
    final list = await _ensureProducts();
    final idx = list.indexWhere((p) => p.id == product.id);
    if (idx >= 0) {
      list[idx] = product;
    } else {
      list.insert(0, product);
    }
    await storage.saveJson(
      _productsKey,
      list.map((e) => e.toJson()).toList(),
    );
  }

  @override
  Future<void> deleteProduct(String productId) async {
    final list = await _ensureProducts();
    list.removeWhere((p) => p.id == productId);
    await storage.saveJson(
      _productsKey,
      list.map((e) => e.toJson()).toList(),
    );
  }

  @override
  Future<void> saveCategory(CategoryModel category) async {
    final list = await _ensureCategories();
    final idx = list.indexWhere((c) => c.id == category.id);
    if (idx >= 0) {
      list[idx] = category;
    } else {
      list.add(category);
    }
    list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    await storage.saveJson(
      _categoriesKey,
      list.map((e) => e.toJson()).toList(),
    );
  }

  @override
  Future<void> deleteCategory(String categoryId) async {
    final list = await _ensureCategories();
    list.removeWhere((c) => c.id == categoryId);
    await storage.saveJson(
      _categoriesKey,
      list.map((e) => e.toJson()).toList(),
    );
  }

  @override
  Future<void> saveAnnouncements(List<AnnouncementModel> items) async {
    _announcementsCache = List<AnnouncementModel>.from(items);
    await storage.saveJson(
      _announcementsKey,
      _announcementsCache!.map((e) => e.toJson()).toList(),
    );
  }

  @override
  Future<void> saveHeroSettings(HeroSettingModel settings) async {
    _heroCache = settings;
    await storage.saveJson(_heroKey, settings.toJson());
  }
}
