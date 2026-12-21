import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/services/api_client/repository/api_repository.dart';
import 'package:s_k_collection/src/core/utils/app_formatters.dart';
import 'package:s_k_collection/src/core/utils/app_validators.dart';
import 'package:s_k_collection/src/modules/admin_module/common/widgets/admin_scaffold.dart';
import 'package:s_k_collection/src/modules/admin_module/products/controller/admin_products_controller.dart';

class AdminProductsView extends GetView<AdminProductsController> {
  const AdminProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Products',
      activeRoute: AppRoutes.adminProducts,
      actions: [
        ElevatedButton.icon(
          onPressed: () => _openProductDialog(context),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Add Product'),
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

        final items = controller.filteredProducts;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.slate200),
              ),
              child: TextField(
                onChanged: (v) => controller.searchQuery.value = v,
                decoration: const InputDecoration(
                  hintText: 'Search by outfit name, SKU, or category...',
                  prefixIcon: Icon(Iconsax.search_normal_1, size: 18),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Products list card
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
                          'No matching products found.',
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
                      itemBuilder: (ctx, i) {
                        final p = items[i];
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  p.image,
                                  width: 56,
                                  height: 70,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.name,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.slate900,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${p.categoryName}  •  ${p.sku}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.slate500,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: [
                                        if (p.isNewArrival)
                                          _MiniTag(
                                            label: 'New Arrival',
                                            bg: AppColors.brand100,
                                            fg: AppColors.brand800,
                                          ),
                                        if (p.isFeatured)
                                          _MiniTag(
                                            label: 'Bestseller',
                                            bg: const Color(0xFFFEF3C7),
                                            fg: const Color(0xFF92400E),
                                          ),
                                        _MiniTag(
                                          label: p.stock == 0
                                              ? 'Out of Stock'
                                              : 'Stock: ${p.stock}',
                                          bg: p.stock <= 5
                                              ? AppColors.dangerBg
                                              : AppColors.emeraldBg,
                                          fg: p.stock <= 5
                                              ? AppColors.danger
                                              : AppColors.emerald,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    AppFormatters.formatPkr(p.effectivePrice),
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.brand900,
                                    ),
                                  ),
                                  if (p.isOnSale)
                                    Text(
                                      AppFormatters.formatPkr(p.price),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: AppColors.slate400,
                                        decoration: TextDecoration.lineThrough,
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        onPressed: () =>
                                            _openProductDialog(context, p),
                                        icon: const Icon(Iconsax.edit_2, size: 17),
                                        color: AppColors.brand700,
                                        tooltip: 'Edit product',
                                      ),
                                      IconButton(
                                        onPressed: () =>
                                            _confirmDelete(context, p),
                                        icon: const Icon(Iconsax.trash, size: 17),
                                        color: AppColors.danger,
                                        tooltip: 'Delete product',
                                      ),
                                    ],
                                  ),
                                ],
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

  void _openProductDialog(BuildContext context, [ProductModel? existing]) {
    controller.prepareForm(existing);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add New Outfit' : 'Edit Outfit'),
        content: SizedBox(
          width: 520,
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
                      decoration: const InputDecoration(labelText: 'Outfit Name *'),
                      validator: (v) => AppValidators.requiredField(v, 'Name'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: controller.selectedCategoryId.value.isEmpty
                                ? null
                                : controller.selectedCategoryId.value,
                            decoration: const InputDecoration(labelText: 'Category'),
                            items: controller.categories
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(c.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) {
                                controller.selectedCategoryId.value = v;
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: controller.skuCtrl,
                            decoration: const InputDecoration(labelText: 'SKU *'),
                            validator: (v) =>
                                AppValidators.requiredField(v, 'SKU'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: controller.priceCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Price (PKR) *'),
                            validator: (v) =>
                                AppValidators.requiredField(v, 'Price'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: controller.salePriceCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Sale Price'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: controller.stockCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Stock *'),
                            validator: (v) =>
                                AppValidators.requiredField(v, 'Stock'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: controller.fabricCtrl,
                            decoration: const InputDecoration(labelText: 'Fabric'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: controller.piecesCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Pieces'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: controller.descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Description'),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Select Photo',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate700,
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
                            width: 56,
                            height: 68,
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
                    Wrap(
                      spacing: 16,
                      children: [
                        FilterChip(
                          label: const Text('New Arrival'),
                          selected: controller.isNewArrival.value,
                          onSelected: (v) => controller.isNewArrival.value = v,
                        ),
                        FilterChip(
                          label: const Text('Bestseller'),
                          selected: controller.isFeatured.value,
                          onSelected: (v) => controller.isFeatured.value = v,
                        ),
                      ],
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
              final ok = await controller.submitProduct();
              if (ok && ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Save Product'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, ProductModel product) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product?'),
        content: Text('Are you sure you want to remove "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await controller.deleteProduct(product);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.label, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}
