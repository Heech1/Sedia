import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/errors/app_exception.dart';
import '../../../services/auth_service.dart';
import '../../../widgets/app_feedback.dart';

class EditProfileController extends GetxController {
  EditProfileController(this._auth);

  final AuthService _auth;

  final formKey = GlobalKey<FormState>();
  late final TextEditingController ownerNameController;
  late final TextEditingController storeNameController;
  late final TextEditingController emailController;
  final RxBool isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    final p = _auth.profile.value;
    ownerNameController = TextEditingController(text: p?.ownerName ?? '');
    storeNameController = TextEditingController(text: p?.storeName ?? '');
    emailController = TextEditingController(text: p?.email ?? '');
  }

  Future<void> save() async {
    if (isSaving.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;
    FocusManager.instance.primaryFocus?.unfocus();

    isSaving.value = true;
    try {
      await _auth.updateProfile(
        ownerName: ownerNameController.text.trim(),
        storeName: storeNameController.text.trim(),
      );
      Get.back<void>();
      AppSnackbar.success('Profil diperbarui');
    } on AppException catch (e) {
      AppSnackbar.error(e.message);
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    ownerNameController.dispose();
    storeNameController.dispose();
    emailController.dispose();
    super.onClose();
  }
}
