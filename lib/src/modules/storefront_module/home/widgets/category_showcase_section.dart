import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';

/// "Shop by Category" portrait grid with warm gradient overlays.
class CategoryShowcaseSection extends StatelessWidget {
  const CategoryShowcaseSection({super.key, required this.categories});

  final List<CategoryModel> categories;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();

    final width = MediaQuery.sizeOf(context).width;
    final cols = ResponsiveLayout.gridColumns(width);

    return Container(
      width: double.infinity,
      color: AppColors.brand50,
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: PageContainer(
        child: Column(
          children: [
            Text(
              AppConstants.categoriesTitle.toUpperCase(),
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
              'Curated silhouettes for every occasion',
              style: TextStyle(fontSize: 13.5, color: AppColors.mutedTaupe),
            ),
            const SizedBox(height: 30),
            LayoutBuilder(
              builder: (_, constraints) {
                final spacing = width <= 639 ? 12.0 : 18.0;
                final itemWidth =
                    (constraints.maxWidth - (spacing * (cols - 1))) / cols;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: categories
                      .map(
                        (cat) => SizedBox(
                          width: itemWidth,
                          child: _CategoryTile(category: cat),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTile extends StatefulWidget {
  const _CategoryTile({required this.category});
  final CategoryModel category;

  @override
  State<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<_CategoryTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => Get.find<StoreShellController>()
            .openCategory(widget.category.slug),
        child: AspectRatio(
          aspectRatio: 4 / 5,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedScale(
                  scale: _hovered ? 1.07 : 1.0,
                  duration: const Duration(milliseconds: 380),
                  curve: Curves.easeOutCubic,
                  child: Image.asset(
                    widget.category.image,
                    fit: BoxFit.cover,
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        AppColors.slate900.withValues(alpha: 0.78),
                        AppColors.slate900.withValues(alpha: 0.14),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          widget.category.name,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppColors.goldLight,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
