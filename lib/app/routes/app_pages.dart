import 'package:get/get.dart';

import '../modules/about/views/about_view.dart';
import '../modules/auth/bindings/auth_bindings.dart';
import '../modules/auth/views/forgot_password_view.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/auth/views/register_view.dart';
import '../modules/categories/bindings/categories_binding.dart';
import '../modules/categories/views/categories_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/movements/bindings/movement_form_binding.dart';
import '../modules/movements/views/movement_form_view.dart';
import '../modules/onboarding/bindings/onboarding_binding.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/products/bindings/product_bindings.dart';
import '../modules/products/views/product_detail_view.dart';
import '../modules/products/views/product_form_view.dart';
import '../modules/profile/bindings/profile_bindings.dart';
import '../modules/profile/views/edit_profile_view.dart';
import '../modules/profile/views/notification_settings_view.dart';
import '../modules/reports/bindings/reports_binding.dart';
import '../modules/reports/views/reports_view.dart';
import '../modules/restock/bindings/restock_binding.dart';
import '../modules/restock/views/restock_view.dart';
import '../modules/scanner/bindings/scanner_binding.dart';
import '../modules/scanner/views/scanner_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';
import 'app_routes.dart';

/// Daftar halaman: setiap route punya view + binding sendiri, sehingga
/// controller dibuat saat halaman dibuka dan dibuang saat ditutup.
abstract final class AppPages {
  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.onboarding,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(name: Routes.register, page: () => const RegisterView(), binding: RegisterBinding()),
    GetPage(
      name: Routes.forgotPassword,
      page: () => const ForgotPasswordView(),
      binding: ForgotPasswordBinding(),
    ),
    GetPage(
      name: Routes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.productDetail,
      page: () => const ProductDetailView(),
      binding: ProductDetailBinding(),
    ),
    GetPage(
      name: Routes.productForm,
      page: () => const ProductFormView(),
      binding: ProductFormBinding(),
      transition: Transition.downToUp,
      fullscreenDialog: true,
    ),
    GetPage(
      name: Routes.scanner,
      page: () => const ScannerView(),
      binding: ScannerBinding(),
      transition: Transition.downToUp,
      fullscreenDialog: true,
    ),
    GetPage(
      name: Routes.movementForm,
      page: () => const MovementFormView(),
      binding: MovementFormBinding(),
      transition: Transition.downToUp,
      fullscreenDialog: true,
    ),
    GetPage(name: Routes.categories, page: () => const CategoriesView(), binding: CategoriesBinding()),
    GetPage(name: Routes.reports, page: () => const ReportsView(), binding: ReportsBinding()),
    GetPage(name: Routes.restock, page: () => const RestockView(), binding: RestockBinding()),
    GetPage(name: Routes.editProfile, page: () => const EditProfileView(), binding: EditProfileBinding()),
    GetPage(
      name: Routes.notificationSettings,
      page: () => const NotificationSettingsView(),
      binding: NotificationSettingsBinding(),
    ),
    GetPage(name: Routes.about, page: () => const AboutView()),
  ];
}
