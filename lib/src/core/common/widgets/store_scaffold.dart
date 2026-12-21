import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/common/widgets/announcement_bar.dart';
import 'package:s_k_collection/src/core/common/widgets/store_footer.dart';
import 'package:s_k_collection/src/core/common/widgets/store_header.dart';
import 'package:s_k_collection/src/core/common/widgets/store_overlays.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';

/// Master storefront layout wrapping every public page with:
/// - Announcement marquee bar
/// - Sticky header + mobile navigation drawer
/// - Scrollable content body
/// - Luxury black footer
/// - Floating overlays (purchase popup, WhatsApp concierge, ShopBot)
class StoreScaffold extends StatefulWidget {
  const StoreScaffold({
    super.key,
    required this.child,
    this.hidePurchasePopup = false,
    this.scrollController,
  });

  final Widget child;
  final bool hidePurchasePopup;
  final ScrollController? scrollController;

  @override
  State<StoreScaffold> createState() => _StoreScaffoldState();
}

class _StoreScaffoldState extends State<StoreScaffold> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final shell = Get.find<StoreShellController>();

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.white,
      drawer: Drawer(
        backgroundColor: AppColors.white,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                color: AppColors.obsidian,
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        AppConstants.logoDarkAsset,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConstants.appName,
                            style: GoogleFonts.playfairDisplay(
                              color: AppColors.goldLight,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Text(
                            AppConstants.tagline,
                            style: TextStyle(
                              color: AppColors.brand200,
                              fontSize: 9,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, color: AppColors.white),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Obx(
                  () => ListView(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    children: [
                      _DrawerLink(
                        label: 'HOME',
                        onTap: () {
                          Navigator.of(context).pop();
                          shell.openHome();
                        },
                      ),
                      _DrawerLink(
                        label: 'NEW ARRIVALS',
                        onTap: () {
                          Navigator.of(context).pop();
                          shell.openCategory('new-arrivals');
                        },
                      ),
                      ...shell.navCategories.map(
                        (cat) => _DrawerLink(
                          label: cat.name.toUpperCase(),
                          onTap: () {
                            Navigator.of(context).pop();
                            shell.openCategory(cat.slug);
                          },
                        ),
                      ),
                      _DrawerLink(
                        label: 'SALE',
                        highlight: true,
                        onTap: () {
                          Navigator.of(context).pop();
                          shell.openCategory('sale');
                        },
                      ),
                      const Divider(height: 28),
                      _DrawerLink(
                        label: 'SHOPPING BAG',
                        onTap: () {
                          Navigator.of(context).pop();
                          Get.toNamed(AppRoutes.cart);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    shell.launchWhatsapp();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.whatsappTeal,
                  ),
                  icon: const Icon(Icons.chat_rounded, size: 18),
                  label: const Text('Order on WhatsApp'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              const AnnouncementBar(),
              StoreHeader(
                onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: widget.scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      widget.child,
                      const StoreFooter(),
                    ],
                  ),
                ),
              ),
            ],
          ),
          StoreOverlays(hidePurchasePopup: widget.hidePurchasePopup),
        ],
      ),
    );
  }
}

class _DrawerLink extends StatelessWidget {
  const _DrawerLink({
    required this.label,
    required this.onTap,
    this.highlight = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      title: Text(
        label,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
          letterSpacing: 1.0,
          color: highlight ? AppColors.brand700 : AppColors.slate800,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        size: 18,
        color: AppColors.slate400,
      ),
    );
  }
}
