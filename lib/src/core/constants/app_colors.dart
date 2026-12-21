import 'package:flutter/material.dart';

/// Brand color tokens matching S&K Collection's gold-on-obsidian crest
/// harmonized with the warm butter/ivory/champagne storefront palette.
class AppColors {
  AppColors._();

  // Warm brand ramp (inspired by butter-cream / champagne / espresso)
  static const Color brand50 = Color(0xFFFAF8F6);
  static const Color brand100 = Color(0xFFF3EDE4);
  static const Color brand200 = Color(0xFFE6D8C7);
  static const Color brand300 = Color(0xFFD4BB9D);
  static const Color brand400 = Color(0xFFBF9A70);
  static const Color brand500 = Color(0xFFAB7F50);
  static const Color brand600 = Color(0xFF916942);
  static const Color brand700 = Color(0xFF755538);
  static const Color brand800 = Color(0xFF5F4630);
  static const Color brand900 = Color(0xFF4F3B2A);
  static const Color brand950 = Color(0xFF2A1E16);

  // S&K Collection signature logo gold & obsidian
  static const Color goldLight = Color(0xFFE8CF8E);
  static const Color gold = Color(0xFFC9A24B);
  static const Color goldDeep = Color(0xFFB58A3A);
  static const Color obsidian = Color(0xFF0B0B0B);
  static const Color footerBg = Color(0xFF000000);
  static const Color footerBorder = Color(0x24FFFFFF);
  static const Color footerTextMuted = Color(0xFFC4C4C4);
  static const Color footerTextLight = Color(0xFFE5E5E5);

  // Surfaces & neutrals
  static const Color white = Color(0xFFFFFFFF);
  static const Color cardCream = Color(0xFFFFFDFB);
  static const Color warmPanel = Color(0xFFF5EEE5);
  static const Color warmBorder = Color(0xFFDFCEBA);
  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);
  static const Color mutedTaupe = Color(0xFF786758);
  static const Color warmGray = Color(0xFF94877C);
  static const Color headingSlate = Color(0xFF253347);

  // Semantic colors
  static const Color ratingStar = Color(0xFFB88932);
  static const Color emerald = Color(0xFF059669);
  static const Color emeraldBg = Color(0xFFECFDF5);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerBg = Color(0xFFFEF2F2);
  static const Color warning = Color(0xFFD97706);
  static const Color warningBg = Color(0xFFFFFBEB);

  // WhatsApp & ShopBot accents
  static const Color whatsapp = Color(0xFF25D366);
  static const Color whatsappDark = Color(0xFF075E54);
  static const Color whatsappTeal = Color(0xFF128C7E);
  static const Color whatsappLight = Color(0xFFC6EEE6);
  static const Color whatsappBubbleBg = Color(0xFFF5F7F6);

  // ChatBot harmonized to S&K bronze/gold theme
  static const Color botPrimary = Color(0xFF4F3B2A);
  static const Color botAccent = Color(0xFF916942);
  static const Color botLight = Color(0xFFF3EDE4);

  // Linear gradients
  static const LinearGradient goldGradient = LinearGradient(
    colors: [goldLight, gold, goldDeep],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient arrivalsBgGradient = LinearGradient(
    colors: [brand50, Color(0xFFF2E9DE), brand50],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
