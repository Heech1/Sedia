import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/app_feedback.dart';

class ForgotPasswordController extends GetxController {
  ForgotPasswordController(this._auth);

  final AuthService _auth;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final RxBool isLoading = false.obs;

  /// `true` setelah email reset terkirim → tampilan berganti ke pesan sukses.
  final RxBool isSent = false.obs;

  @override
  void onInit() {
    super.onInit();
    final prefill = Get.arguments;
    if (prefill is String) emailController.text = prefill;
  }

  Future<void> submit() async {
    if (isLoading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();

    isLoading.value = true;
    try {
      await _auth.sendPasswordReset(emailController.text);
      isSent.value = true;
    } on AppException catch (e) {
      AppSnackbar.error(e.message);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
