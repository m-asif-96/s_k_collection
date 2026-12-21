import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:s_k_collection/src/core/common/widgets/product_card.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';

/// Editorial "New Arrivals" grid matching `arrivals-section` from reference CSS.
class NewArrivalsSection extends StatelessWidget {
  const NewArrivalsSection({
    super.key,
    required this.products,
  });

  final List<ProductModel> products;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) return const SizedBox.shrink();

    final width = MediaQuery.sizeOf(context).width;
    final isMobile = ResponsiveLayout.isMobile(width);
    final cols = ResponsiveLayout.gridColumns(width);

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AppColors.arrivalsBgGradient,
      ),
      padding: EdgeInsets.symmetric(vertical: isMobile ? 48 : 74),
      child: PageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Editorial section heading
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.end,
              runSpacing: 14,
              spacing: 24,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          '✦',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.brand700,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          AppConstants.arrivalsEyebrow,
                          style: GoogleFonts.figtree(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.4,
                            color: AppColors.brand700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    RichText(
                      text: TextSpan(
                        style: GoogleFonts.playfairDisplay(
                          fontSize: isMobile ? 36 : 54,
                          fontWeight: FontWeight.w700,
                          height: 1.08,
                          letterSpacing: -1.0,
                          color: AppColors.brand950,
                        ),
                        children: [
                          const TextSpan(text: 'New '),
                          TextSpan(
                            text: 'Arrivals',
                            style: GoogleFonts.playfairDisplay(
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.italic,
                              color: AppColors.brand600,
                            ),
                          ),
                          const TextSpan(
                            text: '.',
                            style: TextStyle(color: AppColors.brand500),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 320),
                  child: Text(
                    AppConstants.arrivalsIntro,
                    style: GoogleFonts.figtree(
                      fontSize: isMobile ? 13 : 14,
                      height: 1.75,
                      color: AppColors.mutedTaupe,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 26 : 38),

            // Responsive product grid (equal row widths using Wrap + LayoutBuilder)
            LayoutBuilder(
              builder: (_, constraints) {
                final spacing = isMobile ? 12.0 : 22.0;
                final runSpacing = isMobile ? 18.0 : 28.0;
                final itemWidth =
                    (constraints.maxWidth - (spacing * (cols - 1))) / cols;
                return Wrap(
                  spacing: spacing,
                  runSpacing: runSpacing,
                  children: [
                    for (var i = 0; i < products.length; i++)
                      SizedBox(
                        width: itemWidth,
                        child: ProductCard(
                          product: products[i],
                          indexNumber: i + 1,
                        ),
                      ),
                  ],
                );
              },
            ),

            // Editorial divider footnote
            Padding(
              padding: const EdgeInsets.only(top: 38),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Container(width: 48, height: 1, color: AppColors.brand300),
                  ),
                  const Flexible(
                    flex: 3,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        AppConstants.arrivalsFootnote,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          letterSpacing: 0.5,
                          color: AppColors.warmGray,
                        ),
                      ),
                    ),
                  ),
                  Flexible(
                    child: Container(width: 48, height: 1, color: AppColors.brand300),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
