import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/modules/admin_module/common/widgets/admin_scaffold.dart';
import 'package:s_k_collection/src/modules/admin_module/hero_settings/controller/admin_hero_controller.dart';

class AdminHeroView extends GetView<AdminHeroController> {
  const AdminHeroView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminScaffold(
      title: 'Homepage Hero & Video',
      activeRoute: AppRoutes.adminHero,
      child: Obx(() {
        if (controller.isLoading.value) {
          return const SizedBox(
            height: 360,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.brand700),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Live banner preview
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SizedBox(
                height: 240,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      controller.posterAsset.value,
                      fit: BoxFit.cover,
                    ),
                    Container(color: AppColors.brand950.withValues(alpha: 0.56)),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              controller.eyebrowCtrl.text,
                              style: const TextStyle(
                                color: AppColors.goldLight,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2.0,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              controller.titleCtrl.text,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.playfairDisplay(
                                color: AppColors.white,
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              controller.descCtrl.text,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.brand100,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Form card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.slate200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hero Content',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.slate900,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller.eyebrowCtrl,
                    decoration: const InputDecoration(labelText: 'Eyebrow Badge'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller.titleCtrl,
                    decoration: const InputDecoration(labelText: 'Main Headline'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller.descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Subtitle'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller.ctaCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Primary Button Label'),
                  ),
                  const Divider(height: 32),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Enable Hero Background Video',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: const Text(
                      'Optional MP4 URL saved for Firebase/CDN hero video playback.',
                      style: TextStyle(fontSize: 12, color: AppColors.slate500),
                    ),
                    value: controller.videoEnabled.value,
                    onChanged: (v) => controller.videoEnabled.value = v,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller.videoUrlCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Video URL (MP4)',
                      hintText: 'https://cdn.skcollection.pk/hero.mp4',
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Desktop Banner Height: ${controller.bannerHeight.value.round()} px',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate700,
                    ),
                  ),
                  Slider(
                    value: controller.bannerHeight.value,
                    min: 380,
                    max: 720,
                    divisions: 17,
                    activeColor: AppColors.brand800,
                    onChanged: (v) => controller.bannerHeight.value = v,
                  ),
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed:
                          controller.isSaving.value ? null : controller.save,
                      child: controller.isSaving.value
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : const Text('Save Hero Settings'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
