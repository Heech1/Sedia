import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/validators.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_text_field.dart';
import '../controllers/forgot_password_controller.dart';
import '../widgets/auth_scaffold.dart';

class ForgotPasswordView extends GetView<ForgotPasswordController> {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Lupa kata sandi',
      subtitle: 'Masukkan email akunmu. Kami kirim tautan untuk membuat kata sandi baru.',
      showBack: true,
      child: Obx(
        () => controller.isSent.value ? _SentNotice(email: controller.emailController.text) : _form(),
      ),
    );
  }

  Widget _form() {
    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Email',
            controller: controller.emailController,
            hint: 'nama@email.com',
            prefixIcon: LucideIcons.mail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            validator: Validators.email,
            onSubmitted: (_) => controller.submit(),
          ),
          const SizedBox(height: AppSpacing.xl),
          Obx(
            () => AppButton(
              label: 'Kirim tautan reset',
              isLoading: controller.isLoading.value,
              onPressed: controller.submit,
            ),
          ),
        ],
      ),
    );
  }
}

class _SentNotice extends StatelessWidget {
  const _SentNotice({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(color: AppColors.successSoft, shape: BoxShape.circle),
                child: const Icon(LucideIcons.mailCheck, color: AppColors.success, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: 'Tautan reset terkirim ke ',
                    style: AppTypography.body,
                    children: [
                      TextSpan(text: email, style: AppTypography.bodyStrong),
                      const TextSpan(text: '. Cek juga folder spam.'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(label: 'Kembali ke halaman masuk', onPressed: Get.back<void>),
      ],
    );
  }
}
