import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:s_k_collection/src/core/common/widgets/status_badge.dart';
import 'package:s_k_collection/src/core/common/widgets/store_scaffold.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/utils/app_formatters.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';
import 'package:s_k_collection/src/modules/storefront_module/order_confirmation/controller/order_confirmation_controller.dart';

class OrderConfirmationView extends GetView<OrderConfirmationController> {
  const OrderConfirmationView({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = ResponsiveLayout.isMobile(width);

    return StoreScaffold(
      hidePurchasePopup: true,
      child: Obx(() {
        if (controller.isLoading.value) {
          return const SizedBox(
            height: 460,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.brand700),
            ),
          );
        }

        final order = controller.order.value;
        if (order == null) {
          return PageContainer(
            maxWidth: 680,
            padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 20),
            child: Column(
              children: [
                Text(
                  'Order not found',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brand950,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'We could not locate this order number in your session.',
                  style: TextStyle(color: AppColors.slate500),
                ),
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: () => Get.offAllNamed(AppRoutes.home),
                  child: const Text('Return to Store'),
                ),
              ],
            ),
          );
        }

        return PageContainer(
          maxWidth: 740,
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveLayout.horizontalPadding(width),
            vertical: isMobile ? 36 : 56,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Success header
              Column(
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: const BoxDecoration(
                      color: AppColors.emeraldBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppColors.emerald,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Thank you, ${order.customerName}!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isMobile ? 28 : 34,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Your order has been placed successfully with S&K Collection.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: AppColors.slate500),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Receipt card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.slate200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ORDER NUMBER',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.2,
                                color: AppColors.slate400,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              order.orderNumber,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brand950,
                              ),
                            ),
                          ],
                        ),
                        Wrap(
                          spacing: 8,
                          children: [
                            StatusBadge(status: order.status),
                            StatusBadge(status: order.paymentStatus),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 28),
                    ...order.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.nameSnapshot,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.slate800,
                                    ),
                                  ),
                                  Text(
                                    'Size ${item.size}  •  Qty ${item.qty} × ${AppFormatters.formatPkr(item.priceSnapshot)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.slate500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              AppFormatters.formatPkr(item.subtotal),
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.slate800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Shipping',
                          style: TextStyle(fontSize: 13.5, color: AppColors.slate500),
                        ),
                        Text(
                          order.shippingFee == 0
                              ? 'FREE'
                              : AppFormatters.formatPkr(order.shippingFee),
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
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
                          AppFormatters.formatPkr(order.total),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brand900,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 28),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'DELIVERY ADDRESS',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.1,
                                  color: AppColors.slate400,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${order.address}, ${order.city}',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.slate700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                order.phone,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.slate500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'PAYMENT METHOD',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.1,
                                  color: AppColors.slate400,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                order.paymentMethod == 'cod'
                                    ? 'Cash on Delivery'
                                    : 'Card / Bank Transfer',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.slate700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppFormatters.formatDate(order.createdAt),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.slate500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Action buttons
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 12,
                children: [
                  ElevatedButton.icon(
                    onPressed: controller.confirmOnWhatsapp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.whatsappTeal,
                    ),
                    icon: const Icon(Icons.chat_rounded, size: 17),
                    label: const Text('Confirm via WhatsApp'),
                  ),
                  OutlinedButton(
                    onPressed: () => Get.offAllNamed(AppRoutes.home),
                    child: const Text('Continue Shopping'),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }
}
