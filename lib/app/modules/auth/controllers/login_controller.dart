import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/app_feedback.dart';
import 'google_sign_in_mixin.dart';

class LoginController extends GetxController with GoogleSignInMixin {
  LoginController(this._auth);

  final AuthService _auth;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final RxBool isLoading = false.obs;

  Future<void> submit() async {
    if (isLoading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();

    isLoading.value = true;
    try {
      await _auth.login(email: emailController.text, password: passwordController.text);
      await Get.offAllNamed<void>(Routes.home);
    } on AppException catch (e) {
      AppSnackbar.error(e.message);
    } finally {
      isLoading.value = false;
    }
  }

  void goToRegister() => Get.toNamed<void>(Routes.register);

  void goToForgotPassword() =>
      Get.toNamed<void>(Routes.forgotPassword, arguments: emailController.text.trim());

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
