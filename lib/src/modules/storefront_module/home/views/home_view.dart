import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/widgets/store_scaffold.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/modules/storefront_module/home/controller/home_controller.dart';
import 'package:s_k_collection/src/modules/storefront_module/home/widgets/bestsellers_section.dart';
import 'package:s_k_collection/src/modules/storefront_module/home/widgets/category_showcase_section.dart';
import 'package:s_k_collection/src/modules/storefront_module/home/widgets/community_section.dart';
import 'package:s_k_collection/src/modules/storefront_module/home/widgets/editorial_story_section.dart';
import 'package:s_k_collection/src/modules/storefront_module/home/widgets/hero_banner_section.dart';
import 'package:s_k_collection/src/modules/storefront_module/home/widgets/new_arrivals_section.dart';

/// Thin composition view for the S&K Collection storefront home page.
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return StoreScaffold(
      scrollController: controller.scrollController,
      child: Obx(() {
        if (controller.isLoading.value) {
          return const SizedBox(
            height: 520,
            child: Center(
              child: CircularProgressIndicator(color: AppColors.brand700),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HeroBannerSection(
              onShopNewArrivals: controller.scrollToNewArrivals,
            ),
            KeyedSubtree(
              key: controller.newArrivalsKey,
              child: NewArrivalsSection(
                products: controller.newArrivals.toList(),
              ),
            ),
            CategoryShowcaseSection(
              categories: controller.topCategories.toList(),
            ),
            const EditorialStorySection(),
            BestsellersSection(
              products: controller.featuredProducts.toList(),
            ),
            CommunitySection(
              stories: controller.stories.toList(),
              reviews: controller.reviews.toList(),
              isPaused: controller.isCommunityPaused.value,
              onTogglePause: controller.toggleCommunityPause,
            ),
          ],
        );
      }),
    );
  }
}
