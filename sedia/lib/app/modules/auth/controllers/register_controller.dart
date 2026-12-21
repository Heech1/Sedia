import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../routes/app_routes.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/app_feedback.dart';
import 'google_sign_in_mixin.dart';

class RegisterController extends GetxController with GoogleSignInMixin {
  RegisterController(this._auth);

  final AuthService _auth;

  final formKey = GlobalKey<FormState>();
  final ownerNameController = TextEditingController();
  final storeNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  final RxBool isLoading = false.obs;

  Future<void> submit() async {
    if (isLoading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();

    isLoading.value = true;
    try {
      await _auth.register(
        ownerName: ownerNameController.text,
        storeName: storeNameController.text,
        email: emailController.text,
        password: passwordController.text,
      );
      await Get.offAllNamed<void>(Routes.home);
      AppSnackbar.success('Akun dibuat. Selamat datang di Sedia.');
    } on AppException catch (e) {
      AppSnackbar.error(e.message);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    ownerNameController.dispose();
    storeNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.onClose();
  }
}
