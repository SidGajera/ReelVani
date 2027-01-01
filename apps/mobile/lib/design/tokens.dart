import 'package:flutter/material.dart';

/// Design tokens matching docs/DESIGN.md and apps/web/src/styles/tokens.css (85/10/5 system).
/// One orange primary CTA per screen. Obsidian (#0B0F19) ONLY around the 9:16 video stage.
abstract final class AppColors {
  static const Color bg = Color(0xFFF6F6F4);       // 85% stone
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF111827);
  static const Color ink2 = Color(0xFF4B5563);
  static const Color ink3 = Color(0xFF596170);     // WCAG AA >= 5.7:1 on bg & surface
  static const Color line = Color(0xFFE5E7EB);
  static const Color brand = Color(0xFFF97316);    // 5% primary CTA only
  static const Color brandPressed = Color(0xFFEA580C);
  static const Color accent = Color(0xFF6D28D9);   // 10% AI & Policy Shield
  static const Color accentSoft = Color(0xFFF5F3FF);
  static const Color ok = Color(0xFF047857);       // WCAG AA >= 5.2:1 on okSoft & surface
  static const Color okSoft = Color(0xFFECFDF5);
  static const Color gold = Color(0xFFE8A317);     // Kesar captions
  static const Color danger = Color(0xFFB91C1C);
  static const Color dangerSoft = Color(0xFFFEF2F2);
  static const Color stage = Color(0xFF0B0F19);    // ONLY around 9:16 video stage
}

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double minTouchTarget = 48;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double card = 20;
  static const double stage = 28;
  static const double pill = 999;
}

abstract final class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x0D111827),
      blurRadius: 30,
      offset: Offset(0, 8),
    ),
  ];
}

abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
  static const Curve ease = Curves.easeOutCubic;
}

abstract final class AppTypeScale {
  static const String headingFamily = 'Nunito';
  static const String bodyFamily = 'PlusJakartaSans';

  static const TextStyle display = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    height: 1.2,
    color: AppColors.ink,
  );
  static const TextStyle heading = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.3,
    color: AppColors.ink,
  );
  static const TextStyle body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColors.ink,
  );
  static const TextStyle bodyMuted = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: AppColors.ink2,
  );
  static const TextStyle label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.2,
    color: AppColors.ink,
  );
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.3,
    color: AppColors.ink3,
  );
}
