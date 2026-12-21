import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../core/constants/category_icons.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../data/models/product_category.dart';

/// Thumbnail barang: foto (bila ada) atau ikon kategori berlatar lembut.
class ProductThumb extends StatelessWidget {
  const ProductThumb({this.imageBase64, this.category, this.size = 40, this.cacheKey, super.key});

  final String? imageBase64;
  final ProductCategory? category;
  final double size;

  /// Kunci cache dekode gambar (mis. `id + updatedAt`).
  final String? cacheKey;

  /// Hasil dekode base64 disimpan agar tidak didekode ulang setiap build.
  static final Map<String, Uint8List> _cache = {};

  Uint8List? _bytes() {
    final data = imageBase64;
    if (data == null || data.isEmpty) return null;
    final key = cacheKey ?? data.hashCode.toString();
    return _cache.putIfAbsent(key, () {
      if (_cache.length > 200) _cache.clear();
      return base64Decode(data);
    });
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size >= 64 ? AppRadius.lg : AppRadius.sm);
    final bytes = _bytes();
    if (bytes != null) {
      return ClipRRect(
        borderRadius: radius,
        child: Image.memory(bytes, width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true),
      );
    }
    final (fg, bg) = AppColors.categoryColors(category?.colorIndex ?? 7);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg, borderRadius: radius),
      child: Icon(CategoryIcons.of(category?.iconKey), size: size * 0.48, color: fg),
    );
  }
}
