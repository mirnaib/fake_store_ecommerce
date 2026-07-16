import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/providers/api_provider.dart';
import '../../../routes/app_routes.dart';

class SignUpController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool obscureConfirmPassword = true.obs;
  final RxString errorMessage = ''.obs;

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  bool _isValidEmail(String email) {
    final regex = RegExp(r'^[\w.\-]+@([\w-]+\.)+[\w-]{2,4}$');
    return regex.hasMatch(email);
  }

  /// Validates all fields and returns an error message, or null if valid.
  String? _validate() {
    final fullName = fullNameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    if (fullName.isEmpty) {
      return 'Full name is required';
    }
    if (email.isEmpty) {
      return 'Email is required';
    }
    if (!_isValidEmail(email)) {
      return 'Please enter a valid email address';
    }
    if (password.isEmpty) {
      return 'Password is required';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters';
    }
    if (confirmPassword.isEmpty) {
      return 'Please confirm your password';
    }
    if (password != confirmPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  Future<void> signUp() async {
    final validationError = _validate();
    if (validationError != null) {
      errorMessage.value = validationError;
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final fullName = fullNameController.text.trim();
      final nameParts = fullName.split(' ');
      final firstName = nameParts.first;
      final lastName =
      nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

      // FakeStoreAPI accepts a POST to /users to simulate account creation.
      // It does not persist data server-side, so this call validates the
      // flow end-to-end without creating a real backend account.
      final response = await _apiProvider.registerUser({
        'email': emailController.text.trim(),
        'username': emailController.text.trim().split('@').first,
        'password': passwordController.text,
        'name': {
          'firstname': firstName,
          'lastname': lastName,
        },
      });

      if (response.statusCode != 200 && response.statusCode != 201) {
        errorMessage.value = 'Sign up failed. Please try again.';
        return;
      }

      Get.snackbar(
        'Account Created',
        'Your account has been created. Please log in.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );

      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      errorMessage.value = 'Something went wrong. Please try again.';
    } finally {
      isLoading.value = false;
    }
  }

  void goToLogin() {
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  void onClose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}