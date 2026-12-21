import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';

/// Smooth scrolling announcement ticker matching the reference marquee bar.
class AnnouncementBar extends StatefulWidget {
  const AnnouncementBar({super.key});

  @override
  State<AnnouncementBar> createState() => _AnnouncementBarState();
}

class _AnnouncementBarState extends State<AnnouncementBar> {
  final ScrollController _scrollController = ScrollController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final shell = Get.find<StoreShellController>();
    _timer = Timer.periodic(const Duration(milliseconds: 30), (_) {
      if (!mounted || !_scrollController.hasClients) return;
      if (shell.isAnnouncementPaused.value) return;

      final max = _scrollController.position.maxScrollExtent;
      if (max <= 0) return;

      final next = _scrollController.offset + 0.9;
      if (next >= max / 2) {
        _scrollController.jumpTo(0);
      } else {
        _scrollController.jumpTo(next);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shell = Get.find<StoreShellController>();

    return Obx(() {
      final items = shell.announcements;
      if (items.isEmpty) return const SizedBox.shrink();

      final doubled = [...items, ...items, ...items, ...items];
      final paused = shell.isAnnouncementPaused.value;

      return Container(
        height: 40,
        width: double.infinity,
        color: AppColors.obsidian,
        child: Row(
          children: [
            Expanded(
              child: ListView.separated(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: doubled.length,
                separatorBuilder: (_, _) => const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      '✦',
                      style: TextStyle(color: AppColors.gold, fontSize: 10),
                    ),
                  ),
                ),
                itemBuilder: (_, index) {
                  final item = doubled[index];
                  return Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (item.isHot)
                          const Padding(
                            padding: EdgeInsets.only(right: 8),
                            child: Text('🔥', style: TextStyle(fontSize: 13)),
                          ),
                        Text(
                          item.message,
                          style: const TextStyle(
                            color: AppColors.brand100,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Tooltip(
              message: paused ? 'Play announcements' : 'Pause announcements',
              child: InkWell(
                onTap: shell.toggleAnnouncementPause,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Icon(
                    paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                    size: 16,
                    color: AppColors.goldLight,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
