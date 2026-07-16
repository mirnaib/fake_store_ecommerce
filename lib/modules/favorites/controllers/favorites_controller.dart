import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../core/utils/auth_guard.dart';
import '../../../data/models/product_model.dart';
import '../../../routes/app_routes.dart';

/// Manages the wishlist/favorites state and persists it locally using
/// get_storage so favorites survive app restarts.
class FavoritesController extends GetxController {
  final GetStorage _box = GetStorage();
  static const String _favoritesKey = 'FAVORITE_ITEMS';

  final RxList<ProductModel> favorites = <ProductModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadFavorites();
  }

  // ---------------- COMPUTED VALUES ----------------

  int get totalFavoritesCount => favorites.length;

  bool isFavorite(int productId) =>
      favorites.any((product) => product.id == productId);

  // ---------------- AUTH GATE ----------------

  /// Returns true if the user is authenticated. If not, redirects to
  /// the Guest Access screen and returns false so the caller can abort
  /// the action without touching the favorites state.
  bool _ensureAuthenticated({required String featureName}) {
    if (AuthGuard.isAuthenticated) return true;

    Get.toNamed(
      AppRoutes.guestAccess,
      arguments: {
        'featureName': featureName,
        'message': 'Sign in to save products you love and find them '
            'here anytime.',
      },
    );
    return false;
  }

  // ---------------- ACTIONS ----------------

  void toggleFavorite(ProductModel product) {
    if (!_ensureAuthenticated(featureName: 'Favorites')) return;

    if (isFavorite(product.id)) {
      favorites.removeWhere((p) => p.id == product.id);
    } else {
      favorites.add(product);
    }
    _saveFavorites();
  }

  void removeFavorite(int productId) {
    if (!_ensureAuthenticated(featureName: 'Favorites')) return;

    favorites.removeWhere((p) => p.id == productId);
    _saveFavorites();
  }

  void clearFavorites() {
    if (!_ensureAuthenticated(featureName: 'Favorites')) return;

    favorites.clear();
    _saveFavorites();
  }

  // ---------------- PERSISTENCE ----------------

  void _saveFavorites() {
    final data = favorites.map((p) => p.toJson()).toList();
    _box.write(_favoritesKey, jsonEncode(data));
  }

  void _loadFavorites() {
    // Guests should never see a previously logged-in user's favorites.
    if (!AuthGuard.isAuthenticated) {
      favorites.clear();
      return;
    }

    final raw = _box.read<String>(_favoritesKey);
    if (raw == null) return;

    try {
      final List decoded = jsonDecode(raw);
      favorites.value =
          decoded.map((e) => ProductModel.fromJson(e)).toList();
    } catch (_) {
      favorites.clear();
    }
  }

  /// Call this after a successful login to load the user's saved
  /// favorites, and after logout to clear them from memory.
  void refreshForAuthState() {
    _loadFavorites();
  }
}