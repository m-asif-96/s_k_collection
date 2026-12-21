import 'package:flutter/material.dart';
import 'package:s_k_collection/src/core/constants/app_colors.dart';

/// Semantic status pill badge mirroring `status-badge.blade.php`.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    Color bg;
    Color fg;
    String label;

    switch (normalized) {
      case 'confirmed':
      case 'delivered':
      case 'paid':
      case 'completed':
        bg = AppColors.emeraldBg;
        fg = AppColors.emerald;
        label = normalized[0].toUpperCase() + normalized.substring(1);
        break;
      case 'shipped':
        bg = const Color(0xFFEFF6FF);
        fg = const Color(0xFF1D4ED8);
        label = 'Shipped';
        break;
      case 'pending':
        bg = AppColors.warningBg;
        fg = AppColors.warning;
        label = 'Pending';
        break;
      case 'cod_pending':
        bg = AppColors.brand100;
        fg = AppColors.brand800;
        label = 'COD Pending';
        break;
      case 'awaiting_payment':
        bg = AppColors.warningBg;
        fg = AppColors.warning;
        label = 'Awaiting Payment';
        break;
      case 'cancelled':
        bg = AppColors.dangerBg;
        fg = AppColors.danger;
        label = 'Cancelled';
        break;
      default:
        bg = AppColors.slate100;
        fg = AppColors.slate700;
        label = status.replaceAll('_', ' ').toUpperCase();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
