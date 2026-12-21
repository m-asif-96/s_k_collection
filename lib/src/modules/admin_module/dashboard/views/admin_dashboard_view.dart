import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:s_k_collection/src/core/common/widgets/status_badge.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/utils/app_formatters.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';
import 'package:s_k_collection/src/modules/admin_module/common/widgets/admin_scaffold.dart';
import 'package:s_k_collection/src/modules/admin_module/dashboard/controller/admin_dashboard_controller.dart';

class AdminDashboardView extends GetView<AdminDashboardController> {
  const AdminDashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = ResponsiveLayout.isDesktop(width);

    return AdminScaffold(
      title: 'Dashboard',
      activeRoute: AppRoutes.adminDashboard,
      actions: [
        IconButton(
          onPressed: controller.loadDashboard,
          icon: const Icon(Icons.refresh_rounded, size: 20),
          tooltip: 'Refresh metrics',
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

        final cols = isDesktop ? 4 : (ResponsiveLayout.isTablet(width) ? 2 : 1);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Stat cards grid
            LayoutBuilder(
              builder: (_, constraints) {
                const spacing = 16.0;
                final itemWidth =
                    (constraints.maxWidth - spacing * (cols - 1)) / cols;
                final stats = [
                  _StatCard(
                    label: 'Total Revenue',
                    value: AppFormatters.formatPkr(controller.totalRevenue),
                    subtitle: '${controller.orders.length} orders recorded',
                    icon: Iconsax.wallet_money,
                    accent: AppColors.brand700,
                  ),
                  _StatCard(
                    label: 'Pending / Active',
                    value: '${controller.pendingOrdersCount}',
                    subtitle: 'Orders ready to dispatch',
                    icon: Iconsax.shopping_bag,
                    accent: AppColors.emerald,
                  ),
                  _StatCard(
                    label: 'Catalog Outfits',
                    value: '${controller.products.length}',
                    subtitle: '${controller.categories.length} categories live',
                    icon: Iconsax.box,
                    accent: AppColors.headingSlate,
                  ),
                  _StatCard(
                    label: 'Low Stock Alerts',
                    value: '${controller.lowStockCount}',
                    subtitle: '5 or fewer pieces left',
                    icon: Iconsax.warning_2,
                    accent: controller.lowStockCount > 0
                        ? AppColors.warning
                        : AppColors.emerald,
                  ),
                ];

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: stats
                      .map((card) => SizedBox(width: itemWidth, child: card))
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 24),

            // Quick Actions
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: () => Get.offNamed(AppRoutes.adminProducts),
                  icon: const Icon(Iconsax.add_circle, size: 17),
                  label: const Text('Manage Products'),
                ),
                OutlinedButton.icon(
                  onPressed: () => Get.offNamed(AppRoutes.adminOrders),
                  icon: const Icon(Iconsax.shopping_bag, size: 17),
                  label: const Text('View All Orders'),
                ),
                OutlinedButton.icon(
                  onPressed: () => Get.offNamed(AppRoutes.adminAnnouncements),
                  icon: const Icon(Iconsax.notification, size: 17),
                  label: const Text('Edit Announcements'),
                ),
                OutlinedButton.icon(
                  onPressed: () => Get.offNamed(AppRoutes.adminHero),
                  icon: const Icon(Iconsax.video_play, size: 17),
                  label: const Text('Homepage Hero'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Recent Orders + Low Stock side-by-side on desktop
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: _buildRecentOrdersCard()),
                  const SizedBox(width: 20),
                  Expanded(flex: 2, child: _buildLowStockCard()),
                ],
              )
            else ...[
              _buildRecentOrdersCard(),
              const SizedBox(height: 20),
              _buildLowStockCard(),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildRecentOrdersCard() {
    final orders = controller.recentOrders;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Orders',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.slate900,
                ),
              ),
              TextButton(
                onPressed: () => Get.offNamed(AppRoutes.adminOrders),
                child: const Text('See all'),
              ),
            ],
          ),
          const Divider(height: 20),
          if (orders.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'No orders placed yet.',
                  style: TextStyle(color: AppColors.slate500),
                ),
              ),
            )
          else
            ...orders.map(
              (o) => InkWell(
                onTap: () => Get.toNamed(AppRoutes.adminOrderPath(o.orderNumber)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              o.orderNumber,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.brand950,
                              ),
                            ),
                            Text(
                              '${o.customerName} • ${o.city}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.slate500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StatusBadge(status: o.status),
                      const SizedBox(width: 14),
                      Text(
                        AppFormatters.formatPkr(o.total),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.slate800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLowStockCard() {
    final items = controller.lowStockProducts;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Low Stock Outfits',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.slate900,
            ),
          ),
          const Divider(height: 20),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'All outfits are well stocked!',
                  style: TextStyle(color: AppColors.emerald),
                ),
              ),
            )
          else
            ...items.map(
              (p) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        p.image,
                        width: 42,
                        height: 52,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slate800,
                            ),
                          ),
                          Text(
                            p.sku,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.slate400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: p.stock == 0
                            ? AppColors.dangerBg
                            : AppColors.warningBg,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        p.stock == 0 ? 'OUT' : '${p.stock} left',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: p.stock == 0
                              ? AppColors.danger
                              : AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.slate500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.slate900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.slate400,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
        ],
      ),
    );
  }
}
