import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_feedback.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/circle_icon_button.dart';
import '../controllers/scanner_controller.dart';
import '../widgets/scan_overlay.dart';
import '../widgets/scan_result_sheets.dart';

class ScannerView extends GetView<ScannerController> {
  const ScannerView({super.key});

  static const double _frameSize = 260;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            MobileScanner(
              controller: controller.camera,
              onDetect: controller.onDetect,
              errorBuilder: (context, error) =>
                  _CameraError(error: error, onManual: () => _openManual(context)),
            ),
            const ScanOverlay(frameSize: _frameSize),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Row(
                      children: [
                        CircleIconButton(
                          icon: LucideIcons.x,
                          tooltip: 'Tutup',
                          onPressed: Get.back<void>,
                          size: 44,
                          iconSize: 20,
                          background: Colors.white.withValues(alpha: 0.16),
                          foreground: Colors.white,
                        ),
                        const Spacer(),
                        Obx(
                          () => CircleIconButton(
                            icon: controller.torchOn.value
                                ? LucideIcons.flashlightOff
                                : LucideIcons.flashlight,
                            tooltip: controller.torchOn.value ? 'Matikan senter' : 'Nyalakan senter',
                            onPressed: controller.toggleTorch,
                            size: 44,
                            iconSize: 20,
                            background: controller.torchOn.value
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.16),
                            foreground: controller.torchOn.value ? AppColors.textPrimary : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Scan barcode', style: AppTypography.headline.copyWith(color: Colors.white)),
                  const SizedBox(height: AppSpacing.xxs),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    child: Text(
                      controller.hint,
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(color: Colors.white.withValues(alpha: 0.75)),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    child: TextButton.icon(
                      onPressed: () => _openManual(context),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        shape: const StadiumBorder(),
                      ),
                      icon: const Icon(LucideIcons.keyboard, size: 18),
                      label: Text(
                        'Ketik kode manual',
                        style: AppTypography.label.copyWith(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Obx(() {
              if (controller.found.value != null) return FoundProductSheet(controller: controller);
              if (controller.unknownCode.value != null) return UnknownCodeSheet(controller: controller);
              return const SizedBox.shrink();
            }),
          ],
        ),
      ),
    );
  }

  void _openManual(BuildContext context) {
    final textController = TextEditingController();
    AppBottomSheet.show<void>(
      title: 'Ketik kode barcode',
      scrollable: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: textController,
              hint: 'Contoh: 8991234567890',
              autofocus: true,
              prefixIcon: LucideIcons.scanBarcode,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                Get.back<void>();
                controller.submitManual(value);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Cari',
              onPressed: () {
                Get.back<void>();
                controller.submitManual(textController.text);
              },
            ),
          ],
        ),
      ),
    ).whenComplete(textController.dispose);
  }
}

/// Tampilan saat kamera tidak bisa dipakai (izin ditolak, dll).
class _CameraError extends StatelessWidget {
  const _CameraError({required this.error, required this.onManual});

  final MobileScannerException error;
  final VoidCallback onManual;

  @override
  Widget build(BuildContext context) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.cameraOff, color: Colors.white, size: 40),
              const SizedBox(height: AppSpacing.md),
              Text(
                denied ? 'Izin kamera ditolak' : 'Kamera tidak dapat dibuka',
                style: AppTypography.title.copyWith(color: Colors.white),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                denied
                    ? 'Izinkan akses kamera di Pengaturan HP, atau ketik kode barcode secara manual.'
                    : 'Coba tutup dan buka lagi halaman ini, atau ketik kode secara manual.',
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: Colors.white.withValues(alpha: 0.75)),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Ketik kode manual',
                icon: LucideIcons.keyboard,
                expanded: false,
                onPressed: onManual,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
