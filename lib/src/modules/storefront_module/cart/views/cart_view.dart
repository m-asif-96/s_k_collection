import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:s_k_collection/src/core/common/widgets/store_scaffold.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/utils/app_formatters.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';
import 'package:s_k_collection/src/modules/storefront_module/cart/controller/cart_page_controller.dart';

class CartView extends GetView<CartPageController> {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = ResponsiveLayout.isDesktop(width);

    return StoreScaffold(
      child: PageContainer(
        maxWidth: 1080,
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveLayout.horizontalPadding(width),
          vertical: isDesktop ? 42 : 28,
        ),
        child: Obx(() {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Bag',
                style: GoogleFonts.playfairDisplay(
                  fontSize: isDesktop ? 36 : 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate900,
                ),
              ),
              const SizedBox(height: 24),
              if (controller.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 72,
                    horizontal: 24,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.brand50,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.brand200),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Iconsax.shopping_bag,
                        size: 48,
                        color: AppColors.brand400,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Your shopping bag is currently empty.',
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColors.slate600,
                        ),
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton(
                        onPressed: controller.continueShopping,
                        child: const Text('Continue Shopping'),
                      ),
                    ],
                  ),
                )
              else
                isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 2, child: _buildItemList()),
                          const SizedBox(width: 36),
                          SizedBox(width: 340, child: _buildSummaryCard()),
                        ],
                      )
                    : Column(
                        children: [
                          _buildItemList(),
                          const SizedBox(height: 24),
                          _buildSummaryCard(),
                        ],
                      ),
            ],
          );
        }),
      ),
    );
  }

  Widget _buildItemList() {
    return Column(
      children: controller.items.map((item) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.slate200),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InkWell(
                onTap: () =>
                    Get.toNamed(AppRoutes.productPath(item.product.slug)),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: 88,
                    height: 112,
                    color: AppColors.brand50,
                    child: Image.asset(
                      item.product.image,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InkWell(
                                onTap: () => Get.toNamed(
                                  AppRoutes.productPath(item.product.slug),
                                ),
                                child: Text(
                                  item.product.name,
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brand950,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${item.product.categoryName}  •  Size: ${item.selectedSize}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.slate500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => controller.remove(item),
                          icon: const Icon(Iconsax.trash, size: 18),
                          color: AppColors.slate400,
                          hoverColor: AppColors.dangerBg,
                          tooltip: 'Remove item',
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                onPressed: () => controller.decrement(item),
                                icon: const Icon(Icons.remove_rounded, size: 16),
                                visualDensity: VisualDensity.compact,
                                tooltip: 'Decrease quantity',
                              ),
                              SizedBox(
                                width: 24,
                                child: Text(
                                  '${item.qty}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => controller.increment(item),
                                icon: const Icon(Icons.add_rounded, size: 16),
                                visualDensity: VisualDensity.compact,
                                tooltip: 'Increase quantity',
                              ),
                            ],
                          ),
                        ),
                        Text(
                          AppFormatters.formatPkr(item.subtotal),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brand900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSummaryCard() {
    final freeRemaining =
        (AppConstants.freeShippingThreshold - controller.subtotal)
            .clamp(0, AppConstants.freeShippingThreshold);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.slate900,
            ),
          ),
          const SizedBox(height: 16),
          _SummaryRow(
            label: 'Subtotal',
            value: AppFormatters.formatPkr(controller.subtotal),
          ),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'Delivery',
            value: controller.shippingFee == 0
                ? 'FREE'
                : AppFormatters.formatPkr(controller.shippingFee),
            highlight: controller.shippingFee == 0,
          ),
          if (freeRemaining > 0) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.brand50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.brand200),
              ),
              child: Text(
                'Add ${AppFormatters.formatPkr(freeRemaining)} more for FREE nationwide delivery!',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.brand800,
                ),
              ),
            ),
          ],
          const Divider(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate900,
                ),
              ),
              Text(
                AppFormatters.formatPkr(controller.grandTotal),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brand900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: controller.goToCheckout,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            child: const Text('Proceed to Checkout'),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: controller.continueShopping,
            child: const Text(
              'Continue Shopping',
              style: TextStyle(color: AppColors.slate600),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13.5, color: AppColors.slate500),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: highlight ? AppColors.emerald : AppColors.slate800,
          ),
        ),
      ],
    );
  }
}
