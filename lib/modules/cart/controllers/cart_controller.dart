import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../core/utils/auth_guard.dart';
import '../../../data/models/cart_item_model.dart';
import '../../../data/models/product_model.dart';
import '../../../routes/app_routes.dart';

/// Manages the shopping cart state and persists it locally using
/// get_storage so the cart survives app restarts.
class CartController extends GetxController {
  final GetStorage _box = GetStorage();
  static const String _cartKey = 'CART_ITEMS';

  final RxList<CartItemModel> cartItems = <CartItemModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadCart();
  }

  // ---------------- COMPUTED VALUES ----------------

  int get totalItemsCount =>
      cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice =>
      cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  bool isInCart(int productId) =>
      cartItems.any((item) => item.product.id == productId);

  // ---------------- AUTH GATE ----------------

  /// Returns true if the user is authenticated. If not, redirects to
  /// the Guest Access screen and returns false so the caller can abort
  /// the action (add/remove/update) without touching the cart state.
  bool _ensureAuthenticated({required String featureName}) {
    if (AuthGuard.isAuthenticated) return true;

    Get.toNamed(
      AppRoutes.guestAccess,
      arguments: {
        'featureName': featureName,
        'message': 'Sign in to add items to your cart and check out '
            'securely.',
      },
    );
    return false;
  }

  // ---------------- ACTIONS ----------------

  void addToCart(ProductModel product, {int quantity = 1}) {
    if (!_ensureAuthenticated(featureName: 'Cart')) return;

    final index =
    cartItems.indexWhere((item) => item.product.id == product.id);

    if (index >= 0) {
      cartItems[index].quantity += quantity;
      cartItems.refresh();
    } else {
      cartItems.add(CartItemModel(product: product, quantity: quantity));
    }

    _saveCart();

    Get.snackbar(
      'Added to Cart',
      product.title,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 1),
    );
  }

  void removeFromCart(int productId) {
    if (!_ensureAuthenticated(featureName: 'Cart')) return;

    cartItems.removeWhere((item) => item.product.id == productId);
    _saveCart();
  }

  void incrementQuantity(int productId) {
    if (!_ensureAuthenticated(featureName: 'Cart')) return;

    final index =
    cartItems.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      cartItems[index].quantity++;
      cartItems.refresh();
      _saveCart();
    }
  }

  void decrementQuantity(int productId) {
    if (!_ensureAuthenticated(featureName: 'Cart')) return;

    final index =
    cartItems.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (cartItems[index].quantity > 1) {
        cartItems[index].quantity--;
        cartItems.refresh();
      } else {
        cartItems.removeAt(index);
      }
      _saveCart();
    }
  }

  void clearCart() {
    if (!_ensureAuthenticated(featureName: 'Cart')) return;

    cartItems.clear();
    _saveCart();
  }

  // ---------------- PERSISTENCE ----------------

  void _saveCart() {
    final data = cartItems.map((e) => e.toJson()).toList();
    _box.write(_cartKey, jsonEncode(data));
  }

  void _loadCart() {
    // Guests should never see a previously logged-in user's cart.
    if (!AuthGuard.isAuthenticated) {
      cartItems.clear();
      return;
    }

    final raw = _box.read<String>(_cartKey);
    if (raw == null) return;

    try {
      final List decoded = jsonDecode(raw);
      cartItems.value =
          decoded.map((e) => CartItemModel.fromJson(e)).toList();
    } catch (_) {
      cartItems.clear();
    }
  }

  /// Call this after a successful login to load the user's saved cart,
  /// and after logout to clear it from memory.
  void refreshForAuthState() {
    _loadCart();
  }
}