import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';

/// 50/50 Editorial Brand Story split banner creating luxury boutique rhythm.
class EditorialStorySection extends StatelessWidget {
  const EditorialStorySection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = ResponsiveLayout.isDesktop(width);
    final shell = Get.find<StoreShellController>();

    final imageBlock = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: isDesktop ? 4 / 3 : 16 / 10,
        child: Image.asset(
          AppConstants.heroBannerAsset,
          fit: BoxFit.cover,
        ),
      ),
    );

    final copyBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'THE S&K PROMISE',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 2.4,
            color: AppColors.goldDeep,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Crafted for Everyday Grace & Festive Evenings.',
          style: GoogleFonts.playfairDisplay(
            fontSize: isDesktop ? 36 : 28,
            fontWeight: FontWeight.w700,
            height: 1.18,
            color: AppColors.brand950,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'From breathable Swiss lawn to hand-embellished raw silk and plush velvet, every S&K Collection ensemble is tailored with fine threadwork, balanced silhouettes, and lasting comfort.',
          style: TextStyle(
            fontSize: 14.5,
            height: 1.75,
            color: AppColors.mutedTaupe,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton(
              onPressed: () => shell.openCategory('all'),
              child: const Text('Explore All Outfits'),
            ),
            OutlinedButton(
              onPressed: () => shell.launchWhatsapp(),
              child: const Text('Book Styling on WhatsApp'),
            ),
          ],
        ),
      ],
    );

    return Container(
      width: double.infinity,
      color: AppColors.brand100.withValues(alpha: 0.45),
      padding: EdgeInsets.symmetric(vertical: isDesktop ? 68 : 44),
      child: PageContainer(
        child: isDesktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: imageBlock),
                  const SizedBox(width: 52),
                  Expanded(child: copyBlock),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  imageBlock,
                  const SizedBox(height: 28),
                  copyBlock,
                ],
              ),
      ),
    );
  }
}
