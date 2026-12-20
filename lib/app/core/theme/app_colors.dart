import 'package:flutter/material.dart';

/// Seluruh warna aplikasi Sedia (lihat DESIGN.md §2).
///
/// Widget tidak boleh menulis kode warna langsung; selalu ambil dari sini.
abstract final class AppColors {
  // Warna utama
  static const Color primary = Color(0xFF1A56E8);
  static const Color primaryDark = Color(0xFF0F3FB8);
  static const Color primarySoft = Color(0xFFE8EFFE);

  // Permukaan
  static const Color background = Color(0xFFF4F5F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF7F8FA);
  static const Color border = Color(0xFFECEEF3);

  // Teks
  static const Color textPrimary = Color(0xFF12141A);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color ink = Color(0xFF12141A);

  // Makna / status
  static const Color success = Color(0xFF12B76A);
  static const Color successSoft = Color(0xFFE7F8F0);
  static const Color warning = Color(0xFFF79009);
  static const Color warningSoft = Color(0xFFFEF3E2);
  static const Color danger = Color(0xFFF04438);
  static const Color dangerSoft = Color(0xFFFEECEB);
  static const Color neutral = Color(0xFF667085);
  static const Color neutralSoft = Color(0xFFF2F4F7);

  // Grafik & gauge
  static const Color gaugeEmpty = Color(0xFFE4E7EC);
  static const Color hatchLine = Color(0xFFC9CED8);
  static const Color hatchFill = Color(0xFFF2F4F7);
  static const Color skeletonBase = Color(0xFFEEF0F4);
  static const Color skeletonHighlight = Color(0xFFF7F8FA);

  static const List<Color> gaugeWarm = [Color(0xFFFDB022), Color(0xFFF04438)];
  static const List<Color> gaugeCool = [Color(0xFF7DA3F7), Color(0xFF1A56E8)];
  static const List<Color> gaugeSafe = [Color(0xFF6CE9A6), Color(0xFF12B76A)];

  /// Pasangan warna kategori: (warna ikon, warna latar lembut).
  static const List<(Color, Color)> categoryPalette = [
    (Color(0xFF1A56E8), Color(0xFFE8EFFE)),
    (Color(0xFFF79009), Color(0xFFFEF3E2)),
    (Color(0xFF12B76A), Color(0xFFE7F8F0)),
    (Color(0xFF7A5AF8), Color(0xFFF0EDFF)),
    (Color(0xFFEE46BC), Color(0xFFFDEAF7)),
    (Color(0xFF0BA5EC), Color(0xFFE6F6FE)),
    (Color(0xFFCA8504), Color(0xFFFEF7C3)),
    (Color(0xFF667085), Color(0xFFF2F4F7)),
  ];

  /// Ambil pasangan warna kategori berdasarkan indeks (aman untuk indeks berapa pun).
  static (Color, Color) categoryColors(int index) => categoryPalette[index.abs() % categoryPalette.length];
}
