import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';
import 'package:s_k_collection/src/core/models/store_models.dart';
import 'package:s_k_collection/src/core/utils/responsive_layout.dart';

/// Customer Stories & Verified Reviews section echoing `customer-community.blade.php`.
class CommunitySection extends StatefulWidget {
  const CommunitySection({
    super.key,
    required this.stories,
    required this.reviews,
    required this.isPaused,
    required this.onTogglePause,
  });

  final List<CustomerReviewModel> stories;
  final List<CustomerReviewModel> reviews;
  final bool isPaused;
  final VoidCallback onTogglePause;

  @override
  State<CommunitySection> createState() => _CommunitySectionState();
}

class _CommunitySectionState extends State<CommunitySection> {
  final ScrollController _storiesScroll = ScrollController();
  final ScrollController _reviewsScroll = ScrollController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 35), (_) {
      if (!mounted || widget.isPaused) return;

      if (_storiesScroll.hasClients && _storiesScroll.position.maxScrollExtent > 0) {
        final next = _storiesScroll.offset + 0.65;
        if (next >= _storiesScroll.position.maxScrollExtent / 2) {
          _storiesScroll.jumpTo(0);
        } else {
          _storiesScroll.jumpTo(next);
        }
      }

      if (_reviewsScroll.hasClients && _reviewsScroll.position.maxScrollExtent > 0) {
        final next = _reviewsScroll.offset + 0.55;
        if (next >= _reviewsScroll.position.maxScrollExtent / 2) {
          _reviewsScroll.jumpTo(0);
        } else {
          _reviewsScroll.jumpTo(next);
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _storiesScroll.dispose();
    _reviewsScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.stories.isEmpty && widget.reviews.isEmpty) {
      return const SizedBox.shrink();
    }

    final width = MediaQuery.sizeOf(context).width;
    final isMobile = ResponsiveLayout.isMobile(width);
    final storyList = [...widget.stories, ...widget.stories, ...widget.stories];
    final reviewList = [...widget.reviews, ...widget.reviews, ...widget.reviews];

    return Container(
      width: double.infinity,
      color: AppColors.white,
      padding: EdgeInsets.symmetric(vertical: isMobile ? 44 : 68),
      child: Column(
        children: [
          // Stories heading
          PageContainer(
            maxWidth: 820,
            child: Column(
              children: [
                const Text(
                  AppConstants.storiesEyebrow,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.0,
                    color: AppColors.brand600,
                  ),
                ),
                const SizedBox(height: 10),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isMobile ? 28 : 42,
                      fontWeight: FontWeight.w700,
                      color: AppColors.headingSlate,
                      height: 1.2,
                    ),
                    children: [
                      const TextSpan(text: 'Styled by '),
                      TextSpan(
                        text: 'Our Community',
                        style: GoogleFonts.playfairDisplay(
                          fontWeight: FontWeight.w400,
                          fontStyle: FontStyle.italic,
                          color: AppColors.brand600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  AppConstants.storiesSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.slate500,
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: widget.onTogglePause,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.slate300),
                    foregroundColor: AppColors.slate600,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  icon: Icon(
                    widget.isPaused
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                    size: 16,
                  ),
                  label: Text(
                    widget.isPaused ? 'Resume Carousel' : 'Pause Carousel',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Stories carousel
          SizedBox(
            height: 350,
            child: ListView.separated(
              controller: _storiesScroll,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              itemCount: storyList.length,
              separatorBuilder: (_, _) => const SizedBox(width: 22),
              itemBuilder: (_, i) => _StoryCard(
                item: storyList[i],
                width: isMobile ? 275 : 320,
              ),
            ),
          ),

          const SizedBox(height: 44),

          // Reviews heading
          const Text(
            AppConstants.reviewsEyebrow,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.0,
              color: AppColors.brand600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Loved Across Pakistan',
            style: GoogleFonts.playfairDisplay(
              fontSize: isMobile ? 26 : 36,
              fontWeight: FontWeight.w700,
              color: AppColors.brand950,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            AppConstants.reviewsSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13.5, color: AppColors.mutedTaupe),
          ),
          const SizedBox(height: 18),

          // Reviews carousel
          SizedBox(
            height: 255,
            child: ListView.separated(
              controller: _reviewsScroll,
              scrollDirection: Axis.horizontal,
              reverse: true,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              itemCount: reviewList.length,
              separatorBuilder: (_, _) => const SizedBox(width: 22),
              itemBuilder: (_, i) => _ReviewCard(
                item: reviewList[i],
                width: isMobile ? 275 : 325,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.item, required this.width});
  final CustomerReviewModel item;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: AppColors.slate900.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.slate900.withValues(alpha: 0.12),
                  blurRadius: 12,
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(item.productImage, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              item.rating,
              (_) => const Icon(
                Icons.star_rounded,
                size: 18,
                color: AppColors.ratingStar,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: AppColors.headingSlate,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Text(
              item.body,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.55,
                color: AppColors.slate500,
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: AppColors.brand100,
                child: Text(
                  item.initials,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brand800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.slate700,
                      ),
                    ),
                    Text(
                      'Verified Buyer • ${item.city}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.slate400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.item, required this.width});
  final CustomerReviewModel item;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.cardCream,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.brand200),
        boxShadow: [
          BoxShadow(
            color: AppColors.brand950.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: Image.asset(
                  item.productImage,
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
                      item.customerName,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brand950,
                      ),
                    ),
                    Text(
                      '${item.city} • ${item.productName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.warmGray,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(
              item.rating,
              (_) => const Icon(
                Icons.star_rounded,
                size: 16,
                color: AppColors.ratingStar,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: AppColors.headingSlate,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Text(
              item.body,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.55,
                color: AppColors.slate600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
