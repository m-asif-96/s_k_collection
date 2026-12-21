import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';

/// Full-bleed luxury boutique hero banner + refined Trust / USP strip.
class HeroBannerSection extends StatelessWidget {
  const HeroBannerSection({
    super.key,
    required this.onShopNewArrivals,
  });

  final VoidCallback onShopNewArrivals;

  @override
  Widget build(BuildContext context) {
    final shell = Get.find<StoreShellController>();
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = ResponsiveLayout.isMobile(width);

    return Obx(() {
      final h = shell.heroSettings.value;
      final eyebrow = h?.eyebrow ?? AppConstants.heroEyebrow;
      final title = h?.title ?? AppConstants.heroTitle;
      final desc = h?.description ?? AppConstants.heroDescription;
      final cta = h?.ctaLabel ?? AppConstants.heroCta;
      final poster = h?.posterAsset ?? AppConstants.heroBannerAsset;
      final height = isMobile ? 480.0 : (h?.height ?? 560.0);

      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  poster,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
                // Warm cinematic gradient scrim
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.36),
                        AppColors.brand950.withValues(alpha: 0.54),
                        Colors.black.withValues(alpha: 0.62),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: PageContainer(
                    maxWidth: 780,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.obsidian.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: AppColors.goldLight.withValues(alpha: 0.65),
                            ),
                          ),
                          child: Text(
                            eyebrow,
                            style: GoogleFonts.figtree(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.4,
                              color: AppColors.goldLight,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: isMobile ? 42 : 66,
                            fontWeight: FontWeight.w700,
                            height: 1.06,
                            color: AppColors.white,
                            letterSpacing: -1.0,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Text(
                            desc,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.figtree(
                              fontSize: isMobile ? 14 : 16,
                              height: 1.65,
                              color: AppColors.brand100,
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 14,
                          runSpacing: 12,
                          children: [
                            ElevatedButton(
                              onPressed: onShopNewArrivals,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.goldLight,
                                foregroundColor: AppColors.obsidian,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 30,
                                  vertical: 16,
                                ),
                              ),
                              child: Text(
                                cta,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                            OutlinedButton(
                              onPressed: () => shell.openCategory('sale'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.white,
                                side: BorderSide(
                                  color: AppColors.white.withValues(alpha: 0.75),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 16,
                                ),
                              ),
                              child: const Text('Explore Sale Edit'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Boutique Trust / USP Strip
          Container(
            width: double.infinity,
            color: AppColors.obsidian,
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: PageContainer(
              child: Wrap(
                alignment: WrapAlignment.spaceAround,
                runSpacing: 12,
                spacing: 24,
                children: const [
                  _UspItem(
                    icon: Iconsax.truck_fast,
                    label: 'Cash on Delivery Nationwide',
                  ),
                  _UspItem(
                    icon: Iconsax.verify,
                    label: '100% Pure Fabrics & Embroidery',
                  ),
                  _UspItem(
                    icon: Iconsax.refresh,
                    label: '7-Day Easy Size Exchange',
                  ),
                  _UspItem(
                    icon: Iconsax.location,
                    label: 'Lahore Flagship Showroom',
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    });
  }
}

class _UspItem extends StatelessWidget {
  const _UspItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: AppColors.goldLight),
        const SizedBox(width: 9),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w500,
            color: AppColors.brand100,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}
