import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/api_repository.dart';
import 'package:s_k_collection/src/core/utils/app_validators.dart';
import 'package:s_k_collection/src/modules/admin_module/categories/controller/admin_categories_controller.dart';
import 'package:s_k_collection/src/modules/admin_module/common/widgets/admin_scaffold.dart';

class AdminCategoriesView extends GetView<AdminCategoriesController> {
  const AdminCategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Categories',
      activeRoute: AppRoutes.adminCategories,
      actions: [
        ElevatedButton.icon(
          onPressed: () => _openDialog(context),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Add Category'),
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

        return Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.slate200),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.categories.length,
            separatorBuilder: (_, _) => const Divider(color: AppColors.slate100),
            itemBuilder: (ctx, i) {
              final cat = controller.categories[i];
              final count = controller.productCountFor(cat.id);
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        cat.image,
                        width: 56,
                        height: 68,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  cat.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.slate900,
                                  ),
                                ),
                              ),
                              if (cat.isFeatured) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.brand100,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: const Text(
                                    'Featured',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brand800,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '/${cat.slug}  •  Order #${cat.sortOrder}  •  $count outfit${count == 1 ? '' : 's'}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.slate500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _openDialog(context, cat),
                      icon: const Icon(Iconsax.edit_2, size: 18),
                      color: AppColors.brand700,
                      tooltip: 'Edit category',
                    ),
                    IconButton(
                      onPressed: () => controller.deleteCategory(cat),
                      icon: const Icon(Iconsax.trash, size: 18),
                      color: AppColors.danger,
                      tooltip: 'Delete category',
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }),
    );
  }

  void _openDialog(BuildContext context, [CategoryModel? existing]) {
    controller.prepareForm(existing);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Category' : 'Edit Category'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Form(
              key: controller.formKey,
              child: Obx(
                () => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: controller.nameCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Category Name *'),
                      validator: (v) => AppValidators.requiredField(v, 'Name'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: controller.descCtrl,
                      maxLines: 2,
                      decoration:
                          const InputDecoration(labelText: 'Description'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: controller.sortCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Sort Order'),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Cover Image',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ApiRepository.availableProductImages.map((img) {
                        final selected = controller.selectedImage.value == img;
                        return InkWell(
                          onTap: () => controller.selectedImage.value = img,
                          child: Container(
                            width: 50,
                            height: 62,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: selected
                                    ? AppColors.brand700
                                    : AppColors.slate200,
                                width: selected ? 2.5 : 1,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: Image.asset(img, fit: BoxFit.cover),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Show in Homepage Showcase',
                        style: TextStyle(fontSize: 13.5),
                      ),
                      value: controller.isFeatured.value,
                      onChanged: (v) => controller.isFeatured.value = v,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final ok = await controller.submitCategory();
              if (ok && ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Save Category'),
          ),
        ],
      ),
    );
  }
}
