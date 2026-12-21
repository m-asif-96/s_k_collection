import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:s_k_collection/src/core/common/widgets/product_card.dart';
import 'package:s_k_collection/src/core/common/widgets/store_scaffold.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';
import 'package:s_k_collection/src/modules/storefront_module/category/controller/category_controller.dart';

class CategoryView extends GetView<CategoryController> {
  const CategoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = ResponsiveLayout.isMobile(width);
    final cols = ResponsiveLayout.gridColumns(width);

    return StoreScaffold(
      child: Obx(() {
        if (controller.isLoading.value) {
          return const SizedBox(
            height: 460,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.brand700),
            ),
          );
        }

        return PageContainer(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveLayout.horizontalPadding(width),
            vertical: isMobile ? 24 : 38,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Breadcrumb pill (matches category-page.blade.php)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: AppColors.slate100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    InkWell(
                      onTap: () => Get.offAllNamed(AppRoutes.home),
                      child: const Text(
                        'Home',
                        style: TextStyle(fontSize: 12, color: AppColors.slate500),
                      ),
                    ),
                    const Text('/', style: TextStyle(fontSize: 12, color: AppColors.slate400)),
                    if (controller.parentCategory.value != null) ...[
                      InkWell(
                        onTap: () => controller
                            .selectSlug(controller.parentCategory.value!.slug),
                        child: Text(
                          controller.parentCategory.value!.name,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.slate500,
                          ),
                        ),
                      ),
                      const Text('/', style: TextStyle(fontSize: 12, color: AppColors.slate400)),
                    ],
                    Text(
                      controller.displayTitle,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Title & sort dropdown row
              Flex(
                direction: isMobile ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: isMobile
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: isMobile ? 0 : 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.displayTitle,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: isMobile ? 28 : 36,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brand950,
                          ),
                        ),
                        if (controller.displayDescription.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            controller.displayDescription,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.mutedTaupe,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (isMobile) const SizedBox(height: 14),
                  SizedBox(
                    width: 210,
                    child: DropdownButtonFormField<String>(
                      initialValue: controller.sortBy.value,
                      decoration: const InputDecoration(
                        labelText: 'Sort by',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'newest', child: Text('Newest')),
                        DropdownMenuItem(
                          value: 'price_asc',
                          child: Text('Price: Low to High'),
                        ),
                        DropdownMenuItem(
                          value: 'price_desc',
                          child: Text('Price: High to Low'),
                        ),
                      ],
                      onChanged: controller.changeSort,
                    ),
                  ),
                ],
              ),

              // Subcategory / quick filter chips
              if (controller.subCategories.isNotEmpty) ...[
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ...controller.subCategories.map(
                      (sub) => ActionChip(
                        label: Text(
                          sub.name,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: controller.currentSlug.value == sub.slug
                                ? AppColors.white
                                : AppColors.slate700,
                          ),
                        ),
                        backgroundColor:
                            controller.currentSlug.value == sub.slug
                                ? AppColors.brand900
                                : AppColors.white,
                        side: BorderSide(
                          color: controller.currentSlug.value == sub.slug
                              ? AppColors.brand900
                              : AppColors.slate200,
                        ),
                        shape: const StadiumBorder(),
                        onPressed: () => controller.selectSlug(sub.slug),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 28),

              // Product grid or empty state
              if (controller.products.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.slate200),
                    color: AppColors.brand50,
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'No outfits found in this category yet.',
                        style: TextStyle(fontSize: 15, color: AppColors.slate600),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: () => Get.offAllNamed(AppRoutes.home),
                        child: const Text('Back to Home'),
                      ),
                    ],
                  ),
                )
              else ...[
                Text(
                  '${controller.products.length} item${controller.products.length == 1 ? '' : 's'}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.slate500,
                  ),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (_, constraints) {
                    final spacing = isMobile ? 12.0 : 20.0;
                    final runSpacing = isMobile ? 18.0 : 26.0;
                    final itemWidth =
                        (constraints.maxWidth - (spacing * (cols - 1))) / cols;
                    return Wrap(
                      spacing: spacing,
                      runSpacing: runSpacing,
                      children: controller.products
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
