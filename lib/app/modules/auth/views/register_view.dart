import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_text_field.dart';
import '../controllers/register_controller.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/google_sign_in_button.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Buat akun toko',
      subtitle: 'Satu akun untuk satu toko. Data tersimpan aman di cloud.',
      showBack: true,
      footer: AuthFooterLink(text: 'Sudah punya akun?', action: 'Masuk', onTap: Get.back<void>),
      child: Form(
        key: controller.formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Nama pemilik',
                controller: controller.ownerNameController,
                hint: 'Siti Aminah',
                prefixIcon: LucideIcons.userRound,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: (v) => Validators.name(v, field: 'Nama pemilik'),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Nama toko',
                controller: controller.storeNameController,
                hint: 'Toko Berkah Jaya',
                prefixIcon: LucideIcons.store,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: (v) => Validators.name(v, field: 'Nama toko'),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Email',
                controller: controller.emailController,
                hint: 'nama@email.com',
                prefixIcon: LucideIcons.mail,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: Validators.email,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Kata sandi',
                controller: controller.passwordController,
                hint: 'Minimal 8 karakter',
                prefixIcon: LucideIcons.lock,
                isPassword: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.password,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Ulangi kata sandi',
                controller: controller.confirmController,
                hint: 'Ketik ulang kata sandi',
                prefixIcon: LucideIcons.lock,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: Validators.confirmPassword(() => controller.passwordController.text),
                onSubmitted: (_) => controller.submit(),
              ),
              const SizedBox(height: AppSpacing.xl),
              Obx(
                () => AppButton(
                  label: 'Daftar',
                  isLoading: controller.isLoading.value,
                  onPressed: controller.submit,
                ),
              ),
              Obx(
                () => GoogleSignInSection(
                  onPressed: controller.signInWithGoogle,
                  isLoading: controller.isGoogleLoading.value,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
