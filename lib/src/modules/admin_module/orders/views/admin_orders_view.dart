import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:s_k_collection/src/core/common/widgets/status_badge.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/utils/app_formatters.dart';
import 'package:s_k_collection/src/modules/admin_module/common/widgets/admin_scaffold.dart';
import 'package:s_k_collection/src/modules/admin_module/orders/controller/admin_orders_controller.dart';

class AdminOrdersView extends GetView<AdminOrdersController> {
  const AdminOrdersView({super.key});

  static const _filters = [
    ('all', 'All'),
    ('pending', 'Pending'),
    ('confirmed', 'Confirmed'),
    ('shipped', 'Shipped'),
    ('delivered', 'Delivered'),
    ('cancelled', 'Cancelled'),
  ];

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Orders',
      activeRoute: AppRoutes.adminOrders,
      actions: [
        IconButton(
          onPressed: controller.loadOrders,
          icon: const Icon(Icons.refresh_rounded, size: 20),
          tooltip: 'Refresh orders',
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

        final items = controller.filteredOrders;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search & status filters
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.slate200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    onChanged: (v) => controller.searchQuery.value = v,
                    decoration: const InputDecoration(
                      hintText: 'Search by order #, customer name, phone, city...',
                      prefixIcon: Icon(Iconsax.search_normal_1, size: 18),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _filters.map((entry) {
                      final active = controller.statusFilter.value == entry.$1;
                      return ChoiceChip(
                        label: Text(entry.$2),
                        selected: active,
                        selectedColor: AppColors.brand900,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active ? AppColors.white : AppColors.slate700,
                        ),
                        onSelected: (_) =>
                            controller.statusFilter.value = entry.$1,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Orders list
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.slate200),
              ),
              child: items.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(48),
                      child: Center(
                        child: Text(
                          'No matching orders found.',
                          style: TextStyle(color: AppColors.slate500),
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const Divider(color: AppColors.slate100),
                      itemBuilder: (_, i) {
                        final o = items[i];
                        return InkWell(
                          onTap: () => Get.toNamed(
                            AppRoutes.adminOrderPath(o.orderNumber),
                          )?.then((_) => controller.loadOrders()),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        o.orderNumber,
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.brand950,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${o.customerName}  •  ${o.city}  •  ${o.phone}',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.slate600,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${o.items.length} item${o.items.length == 1 ? '' : 's'}  •  ${AppFormatters.formatDate(o.createdAt)}',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.slate400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      AppFormatters.formatPkr(o.total),
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.brand900,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 6,
                                      children: [
                                        StatusBadge(status: o.status),
                                        StatusBadge(status: o.paymentStatus),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      }),
    );
  }
}
