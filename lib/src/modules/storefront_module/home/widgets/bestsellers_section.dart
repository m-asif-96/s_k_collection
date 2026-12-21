import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/common/widgets/product_card.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';

/// "Bestsellers" product showcase section matching the reference home view.
class BestsellersSection extends StatelessWidget {
  const BestsellersSection({super.key, required this.products});

  final List<ProductModel> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    final width = MediaQuery.sizeOf(context).width;
    final cols = ResponsiveLayout.gridColumns(width);

    return Container(
      width: double.infinity,
      color: AppColors.white,
      padding: const EdgeInsets.symmetric(vertical: 58),
      child: PageContainer(
        child: Column(
          children: [
            Text(
              AppConstants.bestsellersTitle.toUpperCase(),
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: AppColors.slate900,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Most-loved outfits chosen by our patrons',
              style: TextStyle(fontSize: 13.5, color: AppColors.mutedTaupe),
            ),
            const SizedBox(height: 32),
            LayoutBuilder(
              builder: (_, constraints) {
                final spacing = width <= 639 ? 12.0 : 20.0;
                final runSpacing = width <= 639 ? 18.0 : 26.0;
                final itemWidth =
                    (constraints.maxWidth - (spacing * (cols - 1))) / cols;
                return Wrap(
                  spacing: spacing,
                  runSpacing: runSpacing,
                  children: products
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
            const SizedBox(height: 32),
            OutlinedButton(
              onPressed: () =>
                  Get.find<StoreShellController>().openCategory('all'),
              child: const Text('View Entire Collection'),
            ),
          ],
        ),
      ),
    );
  }
}
