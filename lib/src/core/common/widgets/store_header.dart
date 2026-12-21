import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:s_k_collection/src/core/common/controllers/cart_controller.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/utils/app_formatters.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';

/// Sticky editorial storefront header with S&K Collection crest,
/// inline product search, reactive cart badge, and category navigation bar.
class StoreHeader extends StatelessWidget {
  const StoreHeader({super.key, this.onOpenDrawer});

  final VoidCallback? onOpenDrawer;

  @override
  Widget build(BuildContext context) {
    final shell = Get.find<StoreShellController>();
    final cart = Get.find<CartController>();
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = ResponsiveLayout.isDesktop(width);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.slate200),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top logo + actions row
          PageContainer(
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveLayout.horizontalPadding(width),
              vertical: isDesktop ? 16 : 12,
            ),
            child: Row(
              children: [
                // Left area (menu button on mobile/tablet, search on desktop)
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: isDesktop
                        ? TextButton.icon(
                            onPressed: shell.toggleSearch,
                            icon: const Icon(
                              Iconsax.search_normal_1,
                              size: 18,
                              color: AppColors.brand900,
                            ),
                            label: const Text(
                              'Search',
                              style: TextStyle(
                                color: AppColors.slate600,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: onOpenDrawer,
                                icon: const Icon(
                                  Icons.menu_rounded,
                                  color: AppColors.brand950,
                                ),
                                tooltip: 'Open menu',
                              ),
                              IconButton(
                                onPressed: shell.toggleSearch,
                                icon: const Icon(
                                  Iconsax.search_normal_1,
                                  size: 20,
                                  color: AppColors.brand950,
                                ),
                                tooltip: 'Search outfits',
                              ),
                            ],
                          ),
                  ),
                ),

                // Center brand crest & wordmark
                InkWell(
                  onTap: shell.openHome,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            AppConstants.logoDarkAsset,
                            width: isDesktop ? 44 : 36,
                            height: isDesktop ? 44 : 36,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'S&K',
                              style: GoogleFonts.playfairDisplay(
                                fontSize: isDesktop ? 24 : 20,
                                fontWeight: FontWeight.w700,
                                height: 0.95,
                                letterSpacing: 1.5,
                                color: AppColors.brand950,
                              ),
                            ),
                            Text(
                              'COLLECTION',
                              style: GoogleFonts.figtree(
                                fontSize: isDesktop ? 9.5 : 8.5,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 2.6,
                                color: AppColors.goldDeep,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Right actions (WhatsApp quick button + Cart badge)
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (isDesktop)
                        IconButton(
                          onPressed: () => shell.launchWhatsapp(),
                          icon: const Icon(
                            Iconsax.message,
                            size: 20,
                            color: AppColors.whatsappTeal,
                          ),
                          tooltip: 'Order on WhatsApp',
                        ),
                      Obx(() {
                        final count = cart.totalQty;
                        return InkWell(
                          onTap: () => Get.toNamed(AppRoutes.cart),
                          borderRadius: BorderRadius.circular(99),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                const Icon(
                                  Iconsax.shopping_bag,
                                  size: 22,
                                  color: AppColors.brand950,
                                ),
                                if (count > 0)
                                  Positioned(
                                    right: -7,
                                    top: -6,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.brand900,
                                        borderRadius: BorderRadius.circular(99),
                                        border: Border.all(
                                          color: AppColors.white,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Text(
                                        '$count',
                                        style: const TextStyle(
                                          color: AppColors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Expandable search bar + instant results
          Obx(() {
            if (!shell.isSearchOpen.value) return const SizedBox.shrink();
            return Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.brand50,
                border: Border(
                  top: BorderSide(color: AppColors.brand200),
                ),
              ),
              child: PageContainer(
                maxWidth: 760,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: shell.searchController,
                      onChanged: shell.onSearchChanged,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: 'Search lawn suits, velvet, silk, SKU...',
                        prefixIcon: const Icon(
                          Iconsax.search_normal_1,
                          size: 18,
                          color: AppColors.brand700,
                        ),
                        suffixIcon: IconButton(
                          onPressed: shell.toggleSearch,
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                      ),
                    ),
                    if (shell.searchResults.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 10),
                        constraints: const BoxConstraints(maxHeight: 280),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.brand200),
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: shell.searchResults.length,
                          separatorBuilder: (_, _) =>
                              const Divider(color: AppColors.slate100),
                          itemBuilder: (_, i) {
                            final product = shell.searchResults[i];
                            return ListTile(
                              onTap: () {
                                shell.toggleSearch();
                                shell.openProduct(product.slug);
                              },
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.asset(
                                  product.image,
                                  width: 44,
                                  height: 54,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              title: Text(
                                product.name,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brand950,
                                ),
                              ),
                              subtitle: Text(
                                product.categoryName,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.mutedTaupe,
                                ),
                              ),
                              trailing: Text(
                                AppFormatters.formatPkr(product.effectivePrice),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brand800,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          }),

          // Desktop category nav row
          if (isDesktop)
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.slate100),
                ),
              ),
              child: Obx(() {
                final cats = shell.navCategories;
                final active = shell.activeTab.value;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 28,
                    runSpacing: 8,
                    children: [
                      _NavLink(
                        label: 'HOME',
                        isActive: active == 'home',
                        onTap: shell.openHome,
                      ),
                      _NavLink(
                        label: 'NEW ARRIVALS',
                        isActive: active == 'new-arrivals',
                        onTap: () => shell.openCategory('new-arrivals'),
                      ),
                      ...cats.map(
                        (cat) => _NavLink(
                          label: cat.name.toUpperCase(),
                          isActive: active == cat.slug,
                          onTap: () => shell.openCategory(cat.slug),
                        ),
                      ),
                      _NavLink(
                        label: 'SALE',
                        accent: true,
                        isActive: active == 'sale',
                        onTap: () => shell.openCategory('sale'),
                      ),
                    ],
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({
    required this.label,
    required this.onTap,
    this.accent = false,
    this.isActive = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool accent;
  final bool isActive;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = _hover || widget.isActive;
    final baseColor = widget.accent ? AppColors.brand700 : AppColors.slate600;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.only(bottom: 3),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: widget.isActive ? AppColors.goldDeep : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 160),
            style: GoogleFonts.figtree(
              fontSize: 12.5,
              fontWeight: (widget.accent || widget.isActive)
                  ? FontWeight.w700
                  : FontWeight.w500,
              letterSpacing: 1.0,
              color: highlighted ? AppColors.brand950 : baseColor,
            ),
            child: Text(widget.label),
          ),
        ),
      ),
    );
  }
}
