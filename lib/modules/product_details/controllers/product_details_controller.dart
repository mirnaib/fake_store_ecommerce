import 'package:get/get.dart';
import '../../../data/models/product_model.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../favorites/controllers/favorites_controller.dart';

class ProductDetailsController extends GetxController {
  final CartController _cartController = Get.find<CartController>();
  final FavoritesController _favoritesController =
  Get.find<FavoritesController>();

  final Rx<ProductModel?> productRx = Rx<ProductModel?>(null);
  final RxInt quantity = 1.obs;

  @override
  void onInit() {
    super.onInit();
    _resolveProduct();
  }

  void _resolveProduct() {
    final args = Get.arguments;
    productRx.value = args is ProductModel ? args : null;
  }

  bool get hasProduct => productRx.value != null;

  void incrementQuantity() => quantity.value++;

  void decrementQuantity() {
    if (quantity.value > 1) quantity.value--;
  }

  double get totalPrice {
    final p = productRx.value;
    if (p == null) return 0.0;
    return p.price * quantity.value;
  }

  bool isFavorite(int productId) =>
      _favoritesController.isFavorite(productId);

  void toggleFavorite() {
    final p = productRx.value;
    if (p == null) return;
    _favoritesController.toggleFavorite(p);
  }

  void addToCart() {
    final p = productRx.value;
    if (p == null) return;
    _cartController.addToCart(p, quantity: quantity.value);
  }
}