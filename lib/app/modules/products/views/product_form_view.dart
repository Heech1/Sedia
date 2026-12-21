import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/category_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/circle_icon_button.dart';
import '../../../widgets/picker_field.dart';
import '../controllers/product_form_controller.dart';
import '../widgets/category_picker.dart';
import '../widgets/product_photo_picker.dart';

class ProductFormView extends GetView<ProductFormController> {
  const ProductFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: AppSpacing.xs),
          child: Center(
            child: CircleIconButton(
              icon: LucideIcons.x,
              onPressed: Get.back<void>,
              tooltip: 'Tutup',
              size: 40,
              background: AppColors.surface,
            ),
          ),
        ),
        title: Text(controller.title),
      ),
      body: Form(
        key: controller.formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
          children: [
            ProductPhotoPicker(controller: controller),
            const SizedBox(height: AppSpacing.md),
            _FormSection(
              title: 'Informasi barang',
              children: [
                AppTextField(
                  label: 'Nama barang',
                  controller: controller.nameController,
                  hint: 'Contoh: Beras Pandan Wangi 5 kg',
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: (v) => Validators.name(v, field: 'Nama barang'),
                ),
                AppTextField(
                  label: 'Barcode (opsional)',
                  controller: controller.barcodeController,
                  hint: 'Scan atau ketik kode',
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  validator: Validators.barcode,
                  suffix: IconButton(
                    tooltip: 'Scan barcode',
                    icon: const Icon(LucideIcons.scanBarcode, color: AppColors.primary),
                    onPressed: controller.scanBarcode,
                  ),
                ),
                _CategoryField(controller: controller),
                Obx(
                  () => PickerField(
                    label: 'Satuan',
                    value: controller.unit.value,
                    icon: LucideIcons.ruler,
                    onTap: controller.pickUnit,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _FormSection(
              title: 'Harga',
              children: [
                _FieldRow(
                  children: [
                    _priceField(
                      'Harga beli',
                      controller.buyPriceController,
                      (v) => Validators.nonNegative(v, field: 'Harga beli'),
                    ),
                    _priceField('Harga jual', controller.sellPriceController, controller.validateSellPrice),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _FormSection(
              title: 'Stok',
              children: [
                _FieldRow(
                  children: [
                    if (!controller.isEditing) _stockField('Stok awal', controller.initialStockController),
                    _stockField('Stok minimum', controller.minStockController),
                  ],
                ),
                Text(
                  controller.isEditing
                      ? 'Untuk mengubah jumlah stok, gunakan Masuk/Keluar atau Koreksi stok di halaman detail.'
                      : 'Kamu akan diingatkan saat stok sama dengan atau di bawah stok minimum.',
                  style: AppTypography.caption,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _FormSection(
              title: 'Catatan',
              children: [
                AppTextField(
                  controller: controller.noteController,
                  hint: 'Contoh: kulak di Toko Makmur, Pasar Rau',
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.md,
            AppSpacing.sm + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Obx(
            () => AppButton(
              label: controller.isEditing ? 'Simpan perubahan' : 'Simpan barang',
              isLoading: controller.isSaving.value,
              onPressed: controller.save,
            ),
          ),
        ),
      ),
    );
  }

  Widget _priceField(String label, TextEditingController field, FormFieldValidator<String> validator) {
    return AppTextField(
      label: label,
      controller: field,
      prefixText: 'Rp ',
      hint: '0',
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      inputFormatters: [ThousandsInputFormatter()],
      validator: validator,
    );
  }

  Widget _stockField(String label, TextEditingController field) {
    return AppTextField(
      label: label,
      controller: field,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      inputFormatters: [DecimalInputFormatter()],
      validator: (v) => Validators.nonNegative(v, field: label),
    );
  }
}

/// Beberapa field sejajar dengan lebar sama.
class _FieldRow extends StatelessWidget {
  const _FieldRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTypography.title),
          for (final child in children) ...[const SizedBox(height: AppSpacing.sm), child],
        ],
      ),
    );
  }
}

class _CategoryField extends StatelessWidget {
  const _CategoryField({required this.controller});

  final ProductFormController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final category = controller.selectedCategory;
      return PickerField(
        label: 'Kategori',
        hint: 'Pilih kategori',
        value: category?.name,
        icon: category == null ? null : CategoryIcons.of(category.iconKey),
        errorText: controller.categoryError.value,
        onTap: () async {
          final picked = await CategoryPicker.show(
            categories: controller.categories,
            selectedId: controller.categoryId.value,
          );
          if (picked != null) controller.selectCategory(picked);
        },
      );
    });
  }
}
