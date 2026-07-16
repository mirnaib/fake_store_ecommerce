import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../data/providers/api_provider.dart';
import '../../../data/services/storage_service.dart';

class EditProfileController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();
  final StorageService _storageService = Get.find<StorageService>();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();

  final RxBool isLoading = false.obs;
  UserModel? _originalUser;

  @override
  void onInit() {
    super.onInit();
    _loadCurrentUser();
  }

  void _loadCurrentUser() {
    final user = _storageService.getUser();
    _originalUser = user;

    if (user != null) {
      firstNameController.text = user.firstname;
      lastNameController.text = user.lastname;
      emailController.text = user.email;
      phoneController.text = user.phone ?? '';
    }
  }

  Future<void> saveProfile() async {
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final email = emailController.text.trim();
    final phone = phoneController.text.trim();

    if (firstName.isEmpty || email.isEmpty) {
      Get.snackbar(
        'Missing Information',
        'First name and email are required',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final user = _originalUser;
    if (user == null) {
      Get.snackbar(
        'Error',
        'No user session found',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isLoading.value = true;

      final updatedUser = user.copyWith(
        email: email,
        firstname: firstName,
        lastname: lastName,
        phone: phone,
      );

      if (user.id != null) {
        await _apiProvider.updateUser(user.id!, updatedUser.toJson());
      }

      await _storageService.saveUser(updatedUser);

      Get.back();
      Get.snackbar(
        'Success',
        'Profile updated successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to update profile. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.onClose();
  }
}