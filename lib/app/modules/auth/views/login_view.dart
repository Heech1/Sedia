import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_text_field.dart';
import '../controllers/login_controller.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/google_sign_in_button.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Selamat datang kembali',
      subtitle: 'Masuk untuk melihat dan mencatat stok tokomu.',
      footer: AuthFooterLink(text: 'Belum punya akun?', action: 'Daftar', onTap: controller.goToRegister),
      child: Form(
        key: controller.formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                validator: Validators.password,
                onSubmitted: (_) => controller.submit(),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: controller.goToForgotPassword,
                  child: Text(
                    'Lupa kata sandi?',
                    style: AppTypography.label.copyWith(color: AppColors.primary),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Obx(
                () => AppButton(
                  label: 'Masuk',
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
