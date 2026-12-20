import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../routes/app_routes.dart';
import '../../../services/preferences_service.dart';

/// Isi satu slide onboarding.
class OnboardingSlide {
  const OnboardingSlide({required this.icon, required this.title, required this.message});

  final IconData icon;
  final String title;
  final String message;
}

class OnboardingController extends GetxController {
  OnboardingController(this._prefs);

  final PreferencesService _prefs;
  final PageController pageController = PageController();
  final RxInt page = 0.obs;

  static const List<OnboardingSlide> slides = [
    OnboardingSlide(
      icon: LucideIcons.scanBarcode,
      title: 'Catat stok sekali scan',
      message: 'Arahkan kamera ke barcode, pilih masuk atau keluar. Stok langsung diperbarui.',
    ),
    OnboardingSlide(
      icon: LucideIcons.bellRing,
      title: 'Tak lagi kehabisan barang',
      message: 'Sedia mengingatkan saat stok menipis dan menyusun daftar kulakan otomatis.',
    ),
    OnboardingSlide(
      icon: LucideIcons.cloudOff,
      title: 'Tetap jalan tanpa sinyal',
      message: 'Data tersimpan di HP dan disinkronkan ke cloud saat internet kembali.',
    ),
  ];

  bool get isLast => page.value == slides.length - 1;

  void onPageChanged(int index) => page.value = index;

  Future<void> next() async {
    if (isLast) return finish();
    await pageController.nextPage(duration: AppDurations.medium, curve: Curves.easeOutCubic);
  }

  Future<void> finish() async {
    await _prefs.setOnboardingSeen();
    await Get.offAllNamed<void>(Routes.login);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
