import 'package:get/get.dart';
import '../../../data/models/user_model.dart';
import '../../../data/services/storage_service.dart';
import '../../../routes/app_routes.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../favorites/controllers/favorites_controller.dart';

class ProfileController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final CartController _cartController = Get.find<CartController>();
  final FavoritesController _favoritesController =
  Get.find<FavoritesController>();

  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);

  @override
  void onInit() {
    super.onInit();
    currentUser.value = _storageService.getUser();
  }

  int get cartItemsCount => _cartController.totalItemsCount;
  int get favoritesCount => _favoritesController.totalFavoritesCount;

  String get displayName {
    final user = currentUser.value;
    if (user == null) return 'Guest User';
    final fullName = user.fullName;
    return fullName.isNotEmpty ? fullName : user.username;
  }

  String get displayEmail => currentUser.value?.email ?? '';

  String get avatarInitial {
    final name = displayName.trim();
    if (name.isEmpty) return '?';
    return name[0].toUpperCase();
  }

  void refreshUser() {
    currentUser.value = _storageService.getUser();
  }

  Future<void> openEditProfile() async {
    await Get.toNamed(AppRoutes.editProfile);
    refreshUser();
  }

  void openAddresses() {
    Get.toNamed(AppRoutes.addresses);
  }

  void openSettings() {
    Get.toNamed(AppRoutes.settings);
  }

  Future<void> logout() async {
    await _storageService.clearSession();
    currentUser.value = null;

    _cartController.refreshForAuthState();
    _favoritesController.refreshForAuthState();

    Get.offAllNamed(AppRoutes.home);
  }
}