import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:s_k_collection/src/core/common/controllers/store_shell_controller.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';

/// Floating storefront overlays matching the reference app:
/// - Recent purchase popup (bottom-left)
/// - WhatsApp concierge widget (bottom-right)
/// - S&K ShopBot assistant widget (above WhatsApp)
class StoreOverlays extends StatelessWidget {
  const StoreOverlays({super.key, this.hidePurchasePopup = false});

  final bool hidePurchasePopup;

  @override
  Widget build(BuildContext context) {
    final shell = Get.find<StoreShellController>();

    return Stack(
      children: [
        // Recent purchase popup (bottom-left)
        if (!hidePurchasePopup)
          Obx(() {
            if (!shell.showPurchasePopup.value ||
                shell.recentPurchases.isEmpty) {
              return const SizedBox.shrink();
            }
            final item = shell.recentPurchases[
                shell.currentPurchaseIndex.value % shell.recentPurchases.length];
            return Positioned(
              left: 16,
              bottom: 18,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 330),
                child: Material(
                  color: AppColors.cardCream,
                  elevation: 10,
                  shadowColor: AppColors.brand950.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.brand200),
                    ),
                    padding: const EdgeInsets.fromLTRB(12, 12, 28, 12),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.asset(
                                item.image,
                                width: 62,
                                height: 78,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text(
                                    'RECENT PURCHASE',
                                    style: TextStyle(
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.5,
                                      color: AppColors.brand600,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${item.customerName} from ${item.city}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.brand950,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.productName,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.mutedTaupe,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  InkWell(
                                    onTap: () =>
                                        shell.openProduct(item.productSlug),
                                    child: Text(
                                      'View outfit • ${item.timeAgo}',
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.brand700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Positioned(
                          right: -20,
                          top: -6,
                          child: IconButton(
                            onPressed: shell.dismissPurchasePopup,
                            icon: const Icon(Icons.close_rounded, size: 16),
                            color: AppColors.mutedTaupe,
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Dismiss',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),

        // Bottom-right floating ShopBot & WhatsApp panels
        Positioned(
          right: 18,
          bottom: 18,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              // ShopBot panel
              Obx(() {
                if (!shell.isBotOpen.value) return const SizedBox.shrink();
                return _ShopBotPanel(shell: shell);
              }),
              // WhatsApp panel
              Obx(() {
                if (!shell.isWhatsappOpen.value) return const SizedBox.shrink();
                return _WhatsappPanel(shell: shell);
              }),
              const SizedBox(height: 8),
              // ShopBot button
              Obx(
                () => Tooltip(
                  message: 'S&K Style Assistant',
                  child: InkWell(
                    onTap: shell.toggleBot,
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: shell.isBotOpen.value
                            ? AppColors.brand950
                            : AppColors.botPrimary,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.goldLight.withValues(alpha: 0.45)),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.brand950.withValues(alpha: 0.28),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(
                        shell.isBotOpen.value
                            ? Icons.close_rounded
                            : Iconsax.magic_star,
                        color: AppColors.goldLight,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // WhatsApp button
              Obx(
                () => Tooltip(
                  message: 'Chat on WhatsApp',
                  child: InkWell(
                    onTap: shell.toggleWhatsapp,
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppColors.whatsapp,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.whatsappTeal.withValues(alpha: 0.35),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Icon(
                        shell.isWhatsappOpen.value
                            ? Icons.close_rounded
                            : Icons.chat_rounded,
                        color: AppColors.white,
                        size: 26,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WhatsappPanel extends StatelessWidget {
  const _WhatsappPanel({required this.shell});
  final StoreShellController shell;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 325,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: AppColors.slate900.withValues(alpha: 0.16),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.whatsappDark,
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.whatsapp,
                  radius: 19,
                  child: Icon(Icons.chat_rounded, color: AppColors.white, size: 19),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'S&K Collection WhatsApp',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Typically replies within minutes',
                        style: TextStyle(
                          color: AppColors.whatsappLight,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: shell.toggleWhatsapp,
                  icon: const Icon(Icons.close_rounded, color: AppColors.white, size: 20),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: AppColors.whatsappBubbleBg,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                'Assalam-o-Alaikum! Need help with sizes, fabric details, or placing a Cash on Delivery order? Write to us directly.',
                style: TextStyle(fontSize: 12.5, height: 1.5, color: AppColors.slate700),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                TextField(
                  controller: shell.whatsappMsgController,
                  maxLines: 3,
                  minLines: 2,
                  style: const TextStyle(fontSize: 12.5),
                  decoration: const InputDecoration(hintText: 'Type your message...'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => shell.launchWhatsapp(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.whatsappTeal,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                        icon: const Icon(Icons.send_rounded, size: 15),
                        label: const Text(
                          'CEO Line',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => shell.launchWhatsapp(manager: true),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.whatsappDark,
                          side: const BorderSide(color: AppColors.whatsappTeal),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                        ),
                        child: const Text(
                          'Manager Line',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopBotPanel extends StatelessWidget {
  const _ShopBotPanel({required this.shell});
  final StoreShellController shell;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 335,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.brand200),
        boxShadow: [
          BoxShadow(
            color: AppColors.brand950.withValues(alpha: 0.18),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.brand950,
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.brand800,
                  radius: 18,
                  child: Icon(Iconsax.magic_star, color: AppColors.goldLight, size: 18),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'S&K Style Assistant',
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Instant help • ${AppConstants.tagline}',
                        style: TextStyle(
                          color: AppColors.goldLight,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: shell.toggleBot,
                  icon: const Icon(Icons.close_rounded, color: AppColors.white, size: 20),
                ),
              ],
            ),
          ),
          Container(
            constraints: const BoxConstraints(maxHeight: 210, minHeight: 140),
            color: AppColors.brand50,
            child: Obx(
              () => ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: shell.botMessages.length,
                itemBuilder: (_, i) {
                  final msg = shell.botMessages[i];
                  return Align(
                    alignment: msg.isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      constraints: const BoxConstraints(maxWidth: 255),
                      decoration: BoxDecoration(
                        color: msg.isUser ? AppColors.brand900 : AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: msg.isUser
                            ? null
                            : Border.all(color: AppColors.brand200),
                      ),
                      child: Text(
                        msg.text,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: msg.isUser
                              ? AppColors.white
                              : AppColors.brand950,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: StoreShellController.botQuickReplies
                  .map(
                    (label) => ActionChip(
                      label: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.brand900,
                        ),
                      ),
                      backgroundColor: AppColors.brand100,
                      side: const BorderSide(color: AppColors.brand200),
                      visualDensity: VisualDensity.compact,
                      onPressed: () => shell.sendBotMessage(label),
                    ),
                  )
                  .toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: shell.botInputController,
                    onSubmitted: shell.sendBotMessage,
                    style: const TextStyle(fontSize: 12.5),
                    decoration: const InputDecoration(
                      hintText: 'Ask about COD, sizes...',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () =>
                      shell.sendBotMessage(shell.botInputController.text),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.brand900,
                    foregroundColor: AppColors.goldLight,
                  ),
                  icon: const Icon(Icons.send_rounded, size: 17),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
