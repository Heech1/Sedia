import 'package:flutter/material.dart';

/// Skala jarak kelipatan 4 (DESIGN.md §4).
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Padding horizontal standar setiap layar.
  static const EdgeInsets screen = EdgeInsets.symmetric(horizontal: md);

  /// Ruang kosong di bawah konten agar tidak tertutup navigasi melayang.
  static const double bottomNavClearance = 104;
}

/// Radius sudut (DESIGN.md §4).
abstract final class AppRadius {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 28;
  static const double full = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius xxlAll = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius fullAll = BorderRadius.all(Radius.circular(full));
}

/// Bayangan lembut ala referensi desain (DESIGN.md §4).
abstract final class AppShadows {
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0A101828), blurRadius: 24, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x08101828), blurRadius: 2, offset: Offset(0, 1)),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(color: Color(0x1A101828), blurRadius: 28, offset: Offset(0, 8)),
  ];
}

/// Durasi animasi standar (DESIGN.md §8).
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 100);
  static const Duration short = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration chart = Duration(milliseconds: 600);
  static const Duration countUp = Duration(milliseconds: 700);
}
