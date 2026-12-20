import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../widgets/app_button.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingView extends GetView<OnboardingController> {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: TextButton(
                  onPressed: controller.finish,
                  child: Text('Lewati', style: AppTypography.label.copyWith(color: AppColors.textSecondary)),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                itemCount: OnboardingController.slides.length,
                itemBuilder: (_, i) => _SlideView(slide: OnboardingController.slides[i]),
              ),
            ),
            Obx(
              () => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(OnboardingController.slides.length, (i) {
                  final active = i == controller.page.value;
                  return AnimatedContainer(
                    duration: AppDurations.medium,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.gaugeEmpty,
                      borderRadius: AppRadius.fullAll,
                    ),
                  );
                }),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Obx(
                () => AppButton(
                  label: controller.isLast ? 'Mulai sekarang' : 'Lanjut',
                  onPressed: controller.next,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});

  final OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: Column(
        children: [
          Expanded(
            flex: 6,
            child: Center(
              child: Container(
                width: 240,
                height: 240,
                decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.floating,
                  ),
                  child: Icon(slide.icon, size: 64, color: AppColors.primary),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Column(
              children: [
                Text(slide.title, style: AppTypography.headline, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  slide.message,
                  style: AppTypography.body.copyWith(color: AppColors.textSecondary, fontSize: 15),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
