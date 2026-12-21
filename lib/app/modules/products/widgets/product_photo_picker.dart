import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/product_thumb.dart';
import '../controllers/product_form_controller.dart';

/// Foto barang di form: ketuk untuk ambil dari kamera, galeri, atau hapus.
class ProductPhotoPicker extends StatelessWidget {
  const ProductPhotoPicker({required this.controller, super.key});

  final ProductFormController controller;

  void _showOptions() {
    AppBottomSheet.show<void>(
      title: 'Foto barang',
      scrollable: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _PhotoOption(
            icon: LucideIcons.camera,
            label: 'Ambil dari kamera',
            onTap: () {
              Get.back<void>();
              controller.pickImage(fromCamera: true);
            },
          ),
          _PhotoOption(
            icon: LucideIcons.image,
            label: 'Pilih dari galeri',
            onTap: () {
              Get.back<void>();
              controller.pickImage(fromCamera: false);
            },
          ),
          if (controller.imageBase64.value != null)
            _PhotoOption(
              icon: LucideIcons.trash2,
              label: 'Hapus foto',
              color: AppColors.danger,
              onTap: () {
                Get.back<void>();
                controller.removeImage();
              },
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: _showOptions,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Obx(
              () => ProductThumb(
                imageBase64: controller.imageBase64.value,
                category: controller.selectedCategory,
                size: 104,
              ),
            ),
            Positioned(
              right: -6,
              bottom: -6,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 3),
                ),
                child: const Icon(LucideIcons.camera, size: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoOption extends StatelessWidget {
  const _PhotoOption({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.textPrimary,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(label, style: AppTypography.bodyStrong.copyWith(color: color)),
      onTap: onTap,
    );
  }
}
