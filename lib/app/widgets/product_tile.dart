import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../core/utils/formatters.dart';
import '../data/models/product.dart';
import '../data/models/product_category.dart';
import 'product_thumb.dart';
import 'stock_status_badge.dart';

/// Baris barang dalam daftar (DESIGN.md §6.6).
class ProductTile extends StatelessWidget {
  const ProductTile({required this.product, this.category, this.onTap, this.trailing, super.key});

  final Product product;
  final ProductCategory? category;
  final VoidCallback? onTap;

  /// Ganti bagian kanan default (stok + status).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final subtitle = [
      category?.name,
      if (product.barcode != null) product.barcode,
    ].whereType<String>().join(' · ');

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            ProductThumb(
              imageBase64: product.imageBase64,
              category: category,
              cacheKey: '${product.id}_${product.updatedAt.millisecondsSinceEpoch}',
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: AppTypography.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            trailing ??
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text.rich(
                      TextSpan(
                        text: Formatters.quantity(product.stock),
                        style: AppTypography.bodyStrong,
                        children: [TextSpan(text: ' ${product.unit}', style: AppTypography.caption)],
                      ),
                    ),
                    const SizedBox(height: 2),
                    StockStatusBadge(status: product.status),
                  ],
                ),
          ],
        ),
      ),
    );
  }
}
