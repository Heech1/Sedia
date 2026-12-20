import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_text_field.dart';
import '../../shared/sub_page_scaffold.dart';
import '../controllers/edit_profile_controller.dart';

class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return SubPageScaffold(
      title: 'Ubah profil',
      body: Form(
        key: controller.formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.xl),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: 'Nama pemilik',
                    controller: controller.ownerNameController,
                    prefixIcon: LucideIcons.userRound,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: (v) => Validators.name(v, field: 'Nama pemilik'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Nama toko',
                    controller: controller.storeNameController,
                    prefixIcon: LucideIcons.store,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    validator: (v) => Validators.name(v, field: 'Nama toko'),
                    onSubmitted: (_) => controller.save(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: 'Email',
                    controller: controller.emailController,
                    prefixIcon: LucideIcons.mail,
                    enabled: false,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Email dipakai untuk masuk dan tidak bisa diubah.',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.sm),
          child: Obx(
            () =>
                AppButton(label: 'Simpan', isLoading: controller.isSaving.value, onPressed: controller.save),
          ),
        ),
      ),
    );
  }
}
