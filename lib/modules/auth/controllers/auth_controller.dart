import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../data/providers/api_provider.dart';
import '../../../data/services/storage_service.dart';
import '../../../routes/app_routes.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../favorites/controllers/favorites_controller.dart';

class AuthController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();
  final StorageService _storageService = Get.find<StorageService>();
  final CartController _cartController = Get.find<CartController>();
  final FavoritesController _favoritesController =
  Get.find<FavoritesController>();

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxString errorMessage = ''.obs;

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);

  @override
  void onInit() {
    super.onInit();
    usernameController.text = 'mor_2314';
    passwordController.text = '83r5^_';
    currentUser.value = _storageService.getUser();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  Future<void> login() async {
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      errorMessage.value = 'username_password_required'.tr;
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final loginResponse = await _apiProvider.login(username, password);

      if ((loginResponse.statusCode != 200 &&
          loginResponse.statusCode != 201) ||
          loginResponse.body == null) {
        errorMessage.value = 'invalid_credentials'.tr;
        return;
      }

      final token = loginResponse.body['token'] as String?;
      if (token == null) {
        errorMessage.value = 'login_failed'.tr;
        return;
      }

      final usersResponse = await _apiProvider.getUserByUsername(username);
      UserModel resolvedUser = UserModel(
        email: '',
        username: username,
        password: password,
      );

      if (usersResponse.statusCode == 200 && usersResponse.body is List) {
        final List usersList = usersResponse.body;
        final match = usersList.firstWhereOrNull(
              (u) => u['username'] == username,
        );
        if (match != null) {
          resolvedUser = UserModel.fromJson(match);
        }
      }

      resolvedUser = resolvedUser.copyWithToken(token);

      await _storageService.saveToken(token);
      await _storageService.saveUser(resolvedUser);
      currentUser.value = resolvedUser;

      _cartController.refreshForAuthState();
      _favoritesController.refreshForAuthState();

      Get.offAllNamed(AppRoutes.home);
    } catch (e) {
      errorMessage.value = 'login_error'.tr;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _storageService.clearSession();
    currentUser.value = null;

    _cartController.refreshForAuthState();
    _favoritesController.refreshForAuthState();

    Get.offAllNamed(AppRoutes.home);
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}