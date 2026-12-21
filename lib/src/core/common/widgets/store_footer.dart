import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';

/// Luxury black editorial footer echoing the reference `store-footer`
/// and showcasing S&K Collection's gold crest and Lahore showroom contact details.
class StoreFooter extends StatelessWidget {
  const StoreFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final shell = Get.find<StoreShellController>();
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = ResponsiveLayout.isMobile(width);
    final isDesktop = ResponsiveLayout.isDesktop(width);

    return Container(
      margin: const EdgeInsets.only(top: 32),
      color: AppColors.footerBg,
      width: double.infinity,
      child: PageContainer(
        padding: EdgeInsets.symmetric(
          horizontal: ResponsiveLayout.horizontalPadding(width),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Topline bar
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.footerBorder),
                ),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                runSpacing: 6,
                spacing: 16,
                children: [
                  Text(
                    AppConstants.tagline,
                    style: GoogleFonts.figtree(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 2.2,
                      color: AppColors.goldLight,
                    ),
                  ),
                  Text(
                    AppConstants.footerTopTag,
                    style: GoogleFonts.figtree(
                      fontSize: 10,
                      letterSpacing: 1.4,
                      color: AppColors.footerTextMuted,
                    ),
                  ),
                ],
              ),
            ),

            // Main footer columns
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 34),
              child: isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _buildStory(shell)),
                        const SizedBox(width: 48),
                        Expanded(child: _buildShopLinks(shell)),
                        const SizedBox(width: 32),
                        Expanded(child: _buildContactLinks(shell)),
                        const SizedBox(width: 32),
                        Expanded(child: _buildPromiseCard()),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStory(shell),
                        const SizedBox(height: 28),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildShopLinks(shell)),
                            const SizedBox(width: 24),
                            Expanded(child: _buildContactLinks(shell)),
                          ],
                        ),
                        const SizedBox(height: 28),
                        _buildPromiseCard(),
                      ],
                    ),
            ),

            // Giant champagne wordmark
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'S&K Collection',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isMobile ? 54 : 112,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -2.0,
                      height: 1.05,
                      color: AppColors.brand200,
                    ),
                  ),
                ),
              ),
            ),

            // Bottom copyright bar
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.footerBorder),
                ),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                runSpacing: 8,
                spacing: 16,
                children: [
                  Text(
                    '© ${DateTime.now().year} ${AppConstants.appName}. All rights reserved.',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.footerTextMuted,
                    ),
                  ),
                  Wrap(
                    spacing: 18,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      InkWell(
                        onTap: () => Get.toNamed(AppRoutes.adminDashboard),
                        child: const Text(
                          'Admin Panel',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.footerTextMuted,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      Text(
                        AppConstants.city,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.goldLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStory(StoreShellController shell) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                AppConstants.logoDarkAsset,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppConstants.footerKicker,
                  style: const TextStyle(
                    fontSize: 9.5,
                    letterSpacing: 2.2,
                    color: AppColors.goldLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppConstants.appName,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          '${AppConstants.footerHeadline}\n${AppConstants.footerHeadlineEm}',
          style: GoogleFonts.playfairDisplay(
            fontSize: 32,
            height: 1.18,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: const Text(
            AppConstants.footerBody,
            style: TextStyle(
              fontSize: 13,
              height: 1.7,
              color: AppColors.footerTextMuted,
            ),
          ),
        ),
        const SizedBox(height: 18),
        InkWell(
          onTap: () => shell.openCategory('new-arrivals'),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.goldLight),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppConstants.footerCta,
                  style: TextStyle(
                    color: AppColors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(width: 24),
                Text(
                  '↗',
                  style: TextStyle(color: AppColors.goldLight, fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildShopLinks(StoreShellController shell) {
    return Obx(
      () => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SHOP',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.6,
              color: AppColors.goldLight,
            ),
          ),
          const SizedBox(height: 18),
          _FooterLink(
            label: 'New Arrivals',
            onTap: () => shell.openCategory('new-arrivals'),
          ),
          ...shell.navCategories.map(
            (cat) => _FooterLink(
              label: cat.name,
              onTap: () => shell.openCategory(cat.slug),
            ),
          ),
          _FooterLink(
            label: 'Sale Edit',
            onTap: () => shell.openCategory('sale'),
          ),
          _FooterLink(
            label: 'Shopping Bag',
            onTap: () => Get.toNamed(AppRoutes.cart),
          ),
        ],
      ),
    );
  }

  Widget _buildContactLinks(StoreShellController shell) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CONTACT & SHOWROOM',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.6,
            color: AppColors.goldLight,
          ),
        ),
        const SizedBox(height: 18),
        _FooterLink(
          label: 'CEO: ${AppConstants.ceoName}\n${AppConstants.ceoPhoneDisplay}',
          onTap: () => shell.launchWhatsapp(),
        ),
        _FooterLink(
          label:
              'Manager: ${AppConstants.managerName}\n${AppConstants.managerPhoneDisplay}',
          onTap: () => shell.launchWhatsapp(manager: true),
        ),
        _FooterLink(
          label: AppConstants.email,
          onTap: shell.launchEmail,
        ),
        const SizedBox(height: 8),
        const Text(
          AppConstants.address,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.6,
            color: AppColors.footerTextMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildPromiseCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0x30FFFFFF)),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(2),
          topRight: Radius.circular(36),
          bottomLeft: Radius.circular(2),
          bottomRight: Radius.circular(2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '✦',
            style: TextStyle(fontSize: 26, color: AppColors.gold),
          ),
          const SizedBox(height: 10),
          Text(
            AppConstants.footerNoteTitle,
            style: GoogleFonts.playfairDisplay(
              fontSize: 21,
              height: 1.38,
              color: AppColors.white,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            AppConstants.footerNoteSub,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.6,
              color: AppColors.footerTextMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: InkWell(
        onTap: onTap,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            height: 1.45,
            color: AppColors.footerTextMuted,
          ),
        ),
      ),
    );
  }
}
