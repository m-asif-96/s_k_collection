import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/routes/app_pages.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';

/// Shared Admin Panel shell mirroring `layouts/admin.blade.php`
/// with obsidian sidebar, S&K gold active accents, responsive drawer & top bar.
class AdminScaffold extends StatefulWidget {
  const AdminScaffold({
    super.key,
    required this.title,
    required this.activeRoute,
    required this.child,
    this.actions,
  });

  final String title;
  final String activeRoute;
  final Widget child;
  final List<Widget>? actions;

  @override
  State<AdminScaffold> createState() => _AdminScaffoldState();
}

class _AdminScaffoldState extends State<AdminScaffold> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const _navItems = [
    _AdminNavItem(
      label: 'Dashboard',
      route: AppRoutes.adminDashboard,
      icon: Iconsax.category,
    ),
    _AdminNavItem(
      label: 'Products',
      route: AppRoutes.adminProducts,
      icon: Iconsax.box,
    ),
    _AdminNavItem(
      label: 'Categories',
      route: AppRoutes.adminCategories,
      icon: Iconsax.tag,
    ),
    _AdminNavItem(
      label: 'Orders',
      route: AppRoutes.adminOrders,
      icon: Iconsax.shopping_bag,
    ),
    _AdminNavItem(
      label: 'Announcement bar',
      route: AppRoutes.adminAnnouncements,
      icon: Iconsax.notification,
    ),
    _AdminNavItem(
      label: 'Homepage hero',
      route: AppRoutes.adminHero,
      icon: Iconsax.video_play,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = ResponsiveLayout.isDesktop(width);

    final sidebar = _buildSidebar(closeOnTap: !isDesktop);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.slate100,
      drawer: isDesktop ? null : Drawer(width: 264, child: sidebar),
      body: Row(
        children: [
          if (isDesktop) SizedBox(width: 260, child: sidebar),
          Expanded(
            child: Column(
              children: [
                // Sticky top header
                Container(
                  height: 64,
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 28 : 14,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    border: Border(
                      bottom: BorderSide(color: AppColors.slate200),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (!isDesktop)
                        IconButton(
                          onPressed: () =>
                              _scaffoldKey.currentState?.openDrawer(),
                          icon: const Icon(Icons.menu_rounded),
                          color: AppColors.slate700,
                        ),
                      Expanded(
                        child: Text(
                          widget.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.figtree(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.slate900,
                          ),
                        ),
                      ),
                      if (widget.actions != null) ...widget.actions!,
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brand50,
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: AppColors.brand200),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 11,
                              backgroundColor: AppColors.brand900,
                              child: const Text(
                                'S',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.goldLight,
                                ),
                              ),
                            ),
                            if (isDesktop) ...[
                              const SizedBox(width: 8),
                              const Text(
                                'Store Manager',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.brand950,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Main scroll area
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(isDesktop ? 28 : 16),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1240),
                        child: widget.child,
                      ),
                    ),
                  ),
                ),

                // Admin footer
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppColors.slate200),
                    ),
                  ),
                  child: Text(
                    '${AppConstants.appName} Admin  •  ${DateTime.now().year}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.slate400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar({required bool closeOnTap}) {
    return Container(
      color: AppColors.slate900,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Brand header
            Container(
              height: 68,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.slate800),
                ),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      AppConstants.logoDarkAsset,
                      width: 38,
                      height: 38,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppConstants.appName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.playfairDisplay(
                            color: AppColors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Text(
                          'ADMIN PANEL',
                          style: TextStyle(
                            color: AppColors.goldLight,
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Navigation list
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Text(
                      'MANAGE',
                      style: TextStyle(
                        color: AppColors.slate500,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  ..._navItems.map((item) {
                    final active = widget.activeRoute == item.route;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Material(
                        color: active ? AppColors.brand900 : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            if (closeOnTap) Navigator.of(context).pop();
                            if (!active) Get.offNamed(item.route);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 11,
                            ),
                            decoration: active
                                ? BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppColors.gold.withValues(alpha: 0.35),
                                    ),
                                  )
                                : null,
                            child: Row(
                              children: [
                                Icon(
                                  item.icon,
                                  size: 19,
                                  color: active
                                      ? AppColors.goldLight
                                      : AppColors.slate400,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    item.label,
                                    style: TextStyle(
                                      color: active
                                          ? AppColors.white
                                          : AppColors.slate300,
                                      fontSize: 13.5,
                                      fontWeight: active
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            // View storefront link
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.slate800),
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  if (closeOnTap) Navigator.of(context).pop();
                  Get.offAllNamed(AppRoutes.home);
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                  child: Row(
                    children: [
                      Icon(
                        Iconsax.export_1,
                        size: 18,
                        color: AppColors.goldLight,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'View Storefront',
                        style: TextStyle(
                          color: AppColors.slate200,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminNavItem {
  const _AdminNavItem({
    required this.label,
    required this.route,
    required this.icon,
  });

  final String label;
  final String route;
  final IconData icon;
}
