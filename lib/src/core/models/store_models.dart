/// Immutable storefront & admin models matching the reference schema
/// and ready for Firebase/Firestore serialization.
class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.image,
    this.parentId,
    this.description = '',
    this.sortOrder = 0,
    this.isFeatured = false,
  });

  final String id;
  final String name;
  final String slug;
  final String image;
  final String? parentId;
  final String description;
  final int sortOrder;
  final bool isFeatured;

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      image: json['image'] as String,
      parentId: json['parent_id'] as String?,
      description: (json['description'] as String?) ?? '',
      sortOrder: (json['sort_order'] as int?) ?? 0,
      isFeatured: (json['is_featured'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'image': image,
        'parent_id': parentId,
        'description': description,
        'sort_order': sortOrder,
        'is_featured': isFeatured,
      };
}

class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.sku,
    required this.categoryId,
    required this.categoryName,
    required this.categorySlug,
    required this.price,
    this.salePrice,
    required this.stock,
    required this.image,
    this.gallery = const [],
    this.description = '',
    this.fabric = '',
    this.sizes = const ['XS', 'S', 'M', 'L', 'XL'],
    this.isNewArrival = false,
    this.isFeatured = false,
    this.rating = 4.9,
    this.reviewCount = 0,
    this.pieces = '3-Piece Unstitched / Stitched',
    this.careNote = 'Dry clean recommended. Do not bleach.',
  });

  final String id;
  final String name;
  final String slug;
  final String sku;
  final String categoryId;
  final String categoryName;
  final String categorySlug;
  final int price;
  final int? salePrice;
  final int stock;
  final String image;
  final List<String> gallery;
  final String description;
  final String fabric;
  final List<String> sizes;
  final bool isNewArrival;
  final bool isFeatured;
  final double rating;
  final int reviewCount;
  final String pieces;
  final String careNote;

  bool get isOnSale => salePrice != null && salePrice! > 0 && salePrice! < price;
  int get effectivePrice => isOnSale ? salePrice! : price;
  bool get inStock => stock > 0;
  List<String> get allImages => [
        image,
        ...gallery.where((img) => img.isNotEmpty && img != image),
      ];

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      sku: json['sku'] as String,
      categoryId: json['category_id'] as String,
      categoryName: json['category_name'] as String,
      categorySlug: json['category_slug'] as String,
      price: (json['price'] as num).toInt(),
      salePrice: (json['sale_price'] as num?)?.toInt(),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      image: json['image'] as String,
      gallery: (json['gallery'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      description: (json['description'] as String?) ?? '',
      fabric: (json['fabric'] as String?) ?? '',
      sizes: (json['sizes'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['XS', 'S', 'M', 'L', 'XL'],
      isNewArrival: (json['is_new_arrival'] as bool?) ?? false,
      isFeatured: (json['is_featured'] as bool?) ?? false,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.9,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      pieces: (json['pieces'] as String?) ?? '3-Piece Suit',
      careNote: (json['care_note'] as String?) ?? 'Dry clean recommended.',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'sku': sku,
        'category_id': categoryId,
        'category_name': categoryName,
        'category_slug': categorySlug,
        'price': price,
        'sale_price': salePrice,
        'stock': stock,
        'image': image,
        'gallery': gallery,
        'description': description,
        'fabric': fabric,
        'sizes': sizes,
        'is_new_arrival': isNewArrival,
        'is_featured': isFeatured,
        'rating': rating,
        'review_count': reviewCount,
        'pieces': pieces,
        'care_note': careNote,
      };
}

class AnnouncementModel {
  const AnnouncementModel({
    required this.id,
    required this.message,
    this.isHot = false,
  });

  final String id;
  final String message;
  final bool isHot;

  AnnouncementModel copyWith({String? message, bool? isHot}) {
    return AnnouncementModel(
      id: id,
      message: message ?? this.message,
      isHot: isHot ?? this.isHot,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'message': message,
        'is_hot': isHot,
      };

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'] as String,
      message: json['message'] as String,
      isHot: (json['is_hot'] as bool?) ?? false,
    );
  }
}

class HeroSettingModel {
  const HeroSettingModel({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.ctaLabel,
    required this.posterAsset,
    this.videoUrl = '',
    this.videoEnabled = false,
    this.height = 540,
  });

  final String eyebrow;
  final String title;
  final String description;
  final String ctaLabel;
  final String posterAsset;
  final String videoUrl;
  final bool videoEnabled;
  final double height;

  HeroSettingModel copyWith({
    String? eyebrow,
    String? title,
    String? description,
    String? ctaLabel,
    String? posterAsset,
    String? videoUrl,
    bool? videoEnabled,
    double? height,
  }) {
    return HeroSettingModel(
      eyebrow: eyebrow ?? this.eyebrow,
      title: title ?? this.title,
      description: description ?? this.description,
      ctaLabel: ctaLabel ?? this.ctaLabel,
      posterAsset: posterAsset ?? this.posterAsset,
      videoUrl: videoUrl ?? this.videoUrl,
      videoEnabled: videoEnabled ?? this.videoEnabled,
      height: height ?? this.height,
    );
  }

  Map<String, dynamic> toJson() => {
        'eyebrow': eyebrow,
        'title': title,
        'description': description,
        'cta_label': ctaLabel,
        'poster_asset': posterAsset,
        'video_url': videoUrl,
        'video_enabled': videoEnabled,
        'height': height,
      };

  factory HeroSettingModel.fromJson(Map<String, dynamic> json) {
    return HeroSettingModel(
      eyebrow: json['eyebrow'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      ctaLabel: json['cta_label'] as String,
      posterAsset: json['poster_asset'] as String,
      videoUrl: (json['video_url'] as String?) ?? '',
      videoEnabled: (json['video_enabled'] as bool?) ?? false,
      height: (json['height'] as num?)?.toDouble() ?? 540,
    );
  }
}

class RecentPurchaseModel {
  const RecentPurchaseModel({
    required this.customerName,
    required this.city,
    required this.productName,
    required this.productSlug,
    required this.image,
    required this.timeAgo,
  });

  final String customerName;
  final String city;
  final String productName;
  final String productSlug;
  final String image;
  final String timeAgo;
}

class CustomerReviewModel {
  const CustomerReviewModel({
    required this.id,
    required this.customerName,
    required this.city,
    required this.initials,
    required this.title,
    required this.body,
    required this.productName,
    required this.productImage,
    required this.rating,
    this.isStory = false,
  });

  final String id;
  final String customerName;
  final String city;
  final String initials;
  final String title;
  final String body;
  final String productName;
  final String productImage;
  final int rating;
  final bool isStory;
}

class CartItemModel {
  const CartItemModel({
    required this.product,
    required this.qty,
    this.selectedSize = 'M',
  });

  final ProductModel product;
  final int qty;
  final String selectedSize;

  int get subtotal => product.effectivePrice * qty;

  CartItemModel copyWith({int? qty, String? selectedSize}) {
    return CartItemModel(
      product: product,
      qty: qty ?? this.qty,
      selectedSize: selectedSize ?? this.selectedSize,
    );
  }

  Map<String, dynamic> toJson() => {
        'product': product.toJson(),
        'qty': qty,
        'selected_size': selectedSize,
      };

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      product: ProductModel.fromJson(json['product'] as Map<String, dynamic>),
      qty: (json['qty'] as num).toInt(),
      selectedSize: (json['selected_size'] as String?) ?? 'M',
    );
  }
}

class OrderItemModel {
  const OrderItemModel({
    required this.productId,
    required this.nameSnapshot,
    required this.imageSnapshot,
    required this.priceSnapshot,
    required this.qty,
    required this.size,
  });

  final String productId;
  final String nameSnapshot;
  final String imageSnapshot;
  final int priceSnapshot;
  final int qty;
  final String size;

  int get subtotal => priceSnapshot * qty;

  Map<String, dynamic> toJson() => {
        'product_id': productId,
        'name_snapshot': nameSnapshot,
        'image_snapshot': imageSnapshot,
        'price_snapshot': priceSnapshot,
        'qty': qty,
        'size': size,
      };

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: json['product_id'] as String,
      nameSnapshot: json['name_snapshot'] as String,
      imageSnapshot: json['image_snapshot'] as String,
      priceSnapshot: (json['price_snapshot'] as num).toInt(),
      qty: (json['qty'] as num).toInt(),
      size: (json['size'] as String?) ?? 'M',
    );
  }
}

class OrderModel {
  const OrderModel({
    required this.orderNumber,
    required this.customerName,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.paymentMethod,
    required this.status,
    required this.paymentStatus,
    required this.subtotal,
    required this.shippingFee,
    required this.total,
    required this.items,
    required this.createdAt,
    this.notes = '',
    this.purchasePopupConsent = false,
  });

  final String orderNumber;
  final String customerName;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String paymentMethod; // 'cod' | 'card'
  final String status; // 'pending' | 'confirmed' | 'shipped' | 'delivered' | 'cancelled'
  final String paymentStatus; // 'cod_pending' | 'awaiting_payment' | 'paid'
  final int subtotal;
  final int shippingFee;
  final int total;
  final List<OrderItemModel> items;
  final DateTime createdAt;
  final String notes;
  final bool purchasePopupConsent;

  OrderModel copyWith({
    String? status,
    String? paymentStatus,
  }) {
    return OrderModel(
      orderNumber: orderNumber,
      customerName: customerName,
      email: email,
      phone: phone,
      address: address,
      city: city,
      paymentMethod: paymentMethod,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      subtotal: subtotal,
      shippingFee: shippingFee,
      total: total,
      items: items,
      createdAt: createdAt,
      notes: notes,
      purchasePopupConsent: purchasePopupConsent,
    );
  }

  Map<String, dynamic> toJson() => {
        'order_number': orderNumber,
        'customer_name': customerName,
        'email': email,
        'phone': phone,
        'address': address,
        'city': city,
        'payment_method': paymentMethod,
        'status': status,
        'payment_status': paymentStatus,
        'subtotal': subtotal,
        'shipping_fee': shippingFee,
        'total': total,
        'items': items.map((e) => e.toJson()).toList(),
        'created_at': createdAt.toIso8601String(),
        'notes': notes,
        'purchase_popup_consent': purchasePopupConsent,
      };

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      orderNumber: json['order_number'] as String,
      customerName: json['customer_name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      address: json['address'] as String,
      city: json['city'] as String,
      paymentMethod: json['payment_method'] as String,
      status: json['status'] as String,
      paymentStatus: json['payment_status'] as String,
      subtotal: (json['subtotal'] as num).toInt(),
      shippingFee: (json['shipping_fee'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num).toInt(),
      items: (json['items'] as List<dynamic>)
          .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['created_at'] as String),
      notes: (json['notes'] as String?) ?? '',
      purchasePopupConsent: (json['purchase_popup_consent'] as bool?) ?? false,
    );
  }
}

class ChatMessageModel {
  const ChatMessageModel({
    required this.text,
    required this.isUser,
    this.timeLabel = '',
  });

  final String text;
  final bool isUser;
  final String timeLabel;
}
