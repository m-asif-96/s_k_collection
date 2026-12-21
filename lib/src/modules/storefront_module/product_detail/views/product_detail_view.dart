import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:s_k_collection/src/core/common/widgets/product_card.dart';
import 'package:s_k_collection/src/core/common/widgets/store_scaffold.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/utils/app_formatters.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';
import 'package:s_k_collection/src/modules/storefront_module/product_detail/controller/product_detail_controller.dart';

class ProductDetailView extends GetView<ProductDetailController> {
  const ProductDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = ResponsiveLayout.isMobile(width);
    final isDesktop = ResponsiveLayout.isDesktop(width);
    final cols = ResponsiveLayout.gridColumns(width);

    return StoreScaffold(
      child: Obx(() {
        if (controller.isLoading.value) {
          return const SizedBox(
            height: 480,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.brand700),
            ),
          );
        }

        final product = controller.product.value;
        if (product == null) {
          return PageContainer(
            padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
            child: Column(
              children: [
                Text(
                  'Outfit not found',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brand950,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'This item may have been moved or sold out.',
                  style: TextStyle(color: AppColors.slate500),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => Get.offAllNamed(AppRoutes.home),
                  child: const Text('Return to Store'),
                ),
              ],
            ),
          );
        }

        final images = product.allImages;
        final activeIdx =
            controller.activeImageIndex.value.clamp(0, images.length - 1);
        final discount = AppFormatters.discountPercent(
          price: product.price,
          salePrice: product.salePrice,
        );

        final galleryWidget = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 4 / 5,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  color: AppColors.brand50,
                  child: Image.asset(
                    images[activeIdx],
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            if (images.length > 1) ...[
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: List.generate(images.length, (index) {
                  final selected = index == activeIdx;
                  return InkWell(
                    onTap: () => controller.selectImage(index),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 72,
                      height: 84,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected
                              ? AppColors.brand700
                              : AppColors.slate200,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Image.asset(images[index], fit: BoxFit.cover),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ],
        );

        final detailsWidget = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.categoryName.toUpperCase(),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.0,
                color: AppColors.brand600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              product.name,
              style: GoogleFonts.playfairDisplay(
                fontSize: isMobile ? 28 : 36,
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: AppColors.brand950,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                ...List.generate(
                  5,
                  (_) => const Icon(
                    Icons.star_rounded,
                    size: 18,
                    color: AppColors.ratingStar,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${product.rating.toStringAsFixed(1)} (${product.reviewCount} reviews)',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.slate500),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  AppFormatters.formatPkr(product.effectivePrice),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brand900,
                  ),
                ),
                if (product.isOnSale) ...[
                  Text(
                    AppFormatters.formatPkr(product.price),
                    style: const TextStyle(
                      fontSize: 17,
                      color: AppColors.slate400,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.brand950,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      'SAVE $discount%',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.goldLight,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Text(
              product.inStock
                  ? 'In Stock (${product.stock} available)'
                  : 'Out of Stock',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: product.inStock ? AppColors.emerald : AppColors.danger,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              product.description,
              style: const TextStyle(
                fontSize: 14.5,
                height: 1.7,
                color: AppColors.slate600,
              ),
            ),
            const SizedBox(height: 20),

            // Fabric & piece summary panel
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.brand50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.brand200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _MetaRow(label: 'Fabric', value: product.fabric),
                  const SizedBox(height: 6),
                  _MetaRow(label: 'Includes', value: product.pieces),
                  const SizedBox(height: 6),
                  _MetaRow(label: 'Care', value: product.careNote),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Size selector
            const Text(
              'Select Size',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.brand950,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: product.sizes.map((size) {
                final active = controller.selectedSize.value == size;
                return ChoiceChip(
                  label: Text(
                    size,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: active ? AppColors.white : AppColors.brand950,
                    ),
                  ),
                  selected: active,
                  selectedColor: AppColors.brand900,
                  backgroundColor: AppColors.white,
                  side: BorderSide(
                    color: active ? AppColors.brand900 : AppColors.slate300,
                  ),
                  onSelected: (_) => controller.selectSize(size),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Quantity stepper + Add to Cart
            if (product.inStock)
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: AppColors.slate300),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: controller.decrementQty,
                          icon: const Icon(Icons.remove_rounded, size: 18),
                          color: AppColors.brand900,
                          tooltip: 'Decrease quantity',
                        ),
                        SizedBox(
                          width: 28,
                          child: Text(
                            '${controller.qty.value}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: controller.incrementQty,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          color: AppColors.brand900,
                          tooltip: 'Increase quantity',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: controller.addToCart,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      icon: const Icon(Iconsax.shopping_bag, size: 18),
                      label: const Text('Add to Bag'),
                    ),
                  ),
                ],
              )
            else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.slate200,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Out of Stock'),
                ),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: controller.orderOnWhatsapp,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.whatsappDark,
                  side: const BorderSide(color: AppColors.whatsappTeal),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.chat_rounded, size: 18),
                label: const Text('Order via WhatsApp'),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'SKU: ${product.sku}  •  Cash on Delivery & 7-Day Size Exchange',
              style: const TextStyle(fontSize: 12, color: AppColors.slate400),
            ),
          ],
        );

        return PageContainer(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveLayout.horizontalPadding(width),
            vertical: isMobile ? 24 : 38,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Breadcrumb
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  InkWell(
                    onTap: () => Get.offAllNamed(AppRoutes.home),
                    child: const Text(
                      'Home',
                      style: TextStyle(fontSize: 12, color: AppColors.slate400),
                    ),
                  ),
                  const Text('/', style: TextStyle(fontSize: 12, color: AppColors.slate300)),
                  InkWell(
                    onTap: () => Get.toNamed(
                      AppRoutes.categoryPath(product.categorySlug),
                    ),
                    child: Text(
                      product.categoryName,
                      style: const TextStyle(fontSize: 12, color: AppColors.slate400),
                    ),
                  ),
                  const Text('/', style: TextStyle(fontSize: 12, color: AppColors.slate300)),
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Main 2-column desktop layout
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: galleryWidget),
                    const SizedBox(width: 48),
                    Expanded(flex: 6, child: detailsWidget),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    galleryWidget,
                    const SizedBox(height: 28),
                    detailsWidget,
                  ],
                ),

              // Related products
              if (controller.related.isNotEmpty) ...[
                const SizedBox(height: 64),
                Text(
                  'You May Also Like',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 22),
                LayoutBuilder(
                  builder: (_, constraints) {
                    final spacing = isMobile ? 12.0 : 20.0;
                    final runSpacing = isMobile ? 18.0 : 24.0;
                    final itemWidth =
                        (constraints.maxWidth - (spacing * (cols - 1))) / cols;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: runSpacing,
                      children: controller.related
                          .map(
                            (p) => SizedBox(
                              width: itemWidth,
                              child: ProductCard(product: p),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ],
          ),
        );
      }),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.brand800,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.slate700,
            ),
          ),
        ),
      ],
    );
  }
}
