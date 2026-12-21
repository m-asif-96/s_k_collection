import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/modules/admin_module/announcements/controller/admin_announcements_controller.dart';
import 'package:s_k_collection/src/modules/admin_module/common/widgets/admin_scaffold.dart';

class AdminAnnouncementsView extends GetView<AdminAnnouncementsController> {
  const AdminAnnouncementsView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Announcement Bar',
      activeRoute: AppRoutes.adminAnnouncements,
      child: Obx(() {
        if (controller.isLoading.value) {
          return const SizedBox(
            height: 320,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.brand700),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Add new announcement card
            Container(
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
                    'Add Announcement',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Messages scroll live across the top bar of the storefront.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.slate500),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller.messageCtrl,
                    onSubmitted: (_) => controller.addAnnouncement(),
                    decoration: const InputDecoration(
                      labelText: 'Announcement Message',
                      hintText: 'e.g. Free shipping on orders above Rs. 5,000!',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      FilterChip(
                        label: const Text('🔥 Highlight with flame icon'),
                        selected: controller.isHot.value,
                        onSelected: (v) => controller.isHot.value = v,
                      ),
                      ElevatedButton.icon(
                        onPressed: controller.addAnnouncement,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add Message'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Active messages list
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.slate200),
              ),
              child: controller.items.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(42),
                      child: Center(
                        child: Text(
                          'No announcement messages active.',
                          style: TextStyle(color: AppColors.slate500),
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.items.length,
                      separatorBuilder: (_, _) =>
                          const Divider(color: AppColors.slate100),
                      itemBuilder: (_, i) {
                        final item = controller.items[i];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 8,
                          ),
                          leading: Text(
                            item.isHot ? '🔥' : '✦',
                            style: TextStyle(
                              fontSize: 18,
                              color: item.isHot
                                  ? AppColors.warning
                                  : AppColors.goldDeep,
                            ),
                          ),
                          title: Text(
                            item.message,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.slate800,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => controller.toggleHot(i),
                                icon: Icon(
                                  item.isHot
                                      ? Icons.local_fire_department_rounded
                                      : Icons.local_fire_department_outlined,
                                  size: 19,
                                  color: item.isHot
                                      ? AppColors.warning
                                      : AppColors.slate400,
                                ),
                                tooltip: 'Toggle flame highlight',
                              ),
                              IconButton(
                                onPressed: () =>
                                    controller.removeAnnouncement(i),
                                icon: const Icon(Iconsax.trash, size: 18),
                                color: AppColors.danger,
                                tooltip: 'Delete message',
                              ),
                            ],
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
