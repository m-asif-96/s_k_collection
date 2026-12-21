import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/widgets/status_badge.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/utils/app_formatters.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';
import 'package:s_k_collection/src/modules/admin_module/common/widgets/admin_scaffold.dart';
import 'package:s_k_collection/src/modules/admin_module/order_detail/controller/admin_order_detail_controller.dart';

class AdminOrderDetailView extends GetView<AdminOrderDetailController> {
  const AdminOrderDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop =
        ResponsiveLayout.isDesktop(MediaQuery.sizeOf(context).width);

    return AdminScaffold(
      title: 'Order Detail',
      activeRoute: AppRoutes.adminOrders,
      actions: [
        TextButton.icon(
          onPressed: () => Get.offNamed(AppRoutes.adminOrders),
          icon: const Icon(Icons.arrow_back_rounded, size: 17),
          label: const Text('All Orders'),
        ),
      ],
      child: Obx(() {
        if (controller.isLoading.value) {
          return const SizedBox(
            height: 360,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.brand700),
            ),
          );
        }

        final o = controller.order.value;
        if (o == null) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(48),
              child: Text('Order not found.'),
            ),
          );
        }

        final itemsCard = Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slate200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Text(
                    o.orderNumber,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brand950,
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      StatusBadge(status: o.status),
                      StatusBadge(status: o.paymentStatus),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Placed on ${AppFormatters.formatDate(o.createdAt)}',
                style: const TextStyle(fontSize: 12.5, color: AppColors.slate500),
              ),
              const Divider(height: 28),
              ...o.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          item.imageSnapshot,
                          width: 52,
                          height: 66,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.nameSnapshot,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.slate900,
                              ),
                            ),
                            Text(
                              'Size ${item.size} • Qty ${item.qty} × ${AppFormatters.formatPkr(item.priceSnapshot)}',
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
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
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
                  const Text('Total', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                    AppFormatters.formatPkr(o.total),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brand900,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

        final controlsCard = Column(
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.slate200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Update Status',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: o.status,
                    decoration: const InputDecoration(labelText: 'Order Status'),
                    items: const [
                      DropdownMenuItem(value: 'pending', child: Text('Pending')),
                      DropdownMenuItem(
                        value: 'confirmed',
                        child: Text('Confirmed'),
                      ),
                      DropdownMenuItem(value: 'shipped', child: Text('Shipped')),
                      DropdownMenuItem(
                        value: 'delivered',
                        child: Text('Delivered'),
                      ),
                      DropdownMenuItem(
                        value: 'cancelled',
                        child: Text('Cancelled'),
                      ),
                    ],
                    onChanged: controller.updateStatus,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: o.paymentStatus,
                    decoration:
                        const InputDecoration(labelText: 'Payment Status'),
                    items: const [
                      DropdownMenuItem(
                        value: 'cod_pending',
                        child: Text('COD Pending'),
                      ),
                      DropdownMenuItem(
                        value: 'awaiting_payment',
                        child: Text('Awaiting Payment'),
                      ),
                      DropdownMenuItem(value: 'paid', child: Text('Paid')),
                    ],
                    onChanged: controller.updatePaymentStatus,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.slate200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Customer & Delivery',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    o.customerName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  Text(o.email, style: const TextStyle(fontSize: 12.5, color: AppColors.slate600)),
                  Text(o.phone, style: const TextStyle(fontSize: 12.5, color: AppColors.slate600)),
                  const SizedBox(height: 8),
                  Text(
                    '${o.address}, ${o.city}',
                    style: const TextStyle(fontSize: 13, color: AppColors.slate700),
                  ),
                  if (o.notes.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Note: ${o.notes}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: AppColors.mutedTaupe,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  ElevatedButton.icon(
                    onPressed: controller.messageCustomerWhatsapp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.whatsappTeal,
                    ),
                    icon: const Icon(Icons.chat_rounded, size: 17),
                    label: const Text('WhatsApp Customer'),
                  ),
                ],
              ),
            ),
          ],
        );

        return isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: itemsCard),
                  const SizedBox(width: 20),
                  Expanded(flex: 2, child: controlsCard),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  itemsCard,
                  const SizedBox(height: 18),
                  controlsCard,
                ],
              );
      }),
    );
  }
}
