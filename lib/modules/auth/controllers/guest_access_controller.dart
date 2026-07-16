import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

class GuestAccessController extends GetxController {
  final RxString featureName = 'this feature'.obs;
  final RxString customMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      featureName.value = args['featureName'] ?? 'this feature';
      customMessage.value = args['message'] ?? '';
    }
  }

  String get displayMessage {
    if (customMessage.value.isNotEmpty) return customMessage.value;
    return 'Sign in to unlock ${featureName.value}, save your favorite '
        'products, and check out with ease.';
  }

  void goToLogin() {
    Get.toNamed(AppRoutes.login);
  }

  void continueBrowsing() {
    if (Get.previousRoute.isNotEmpty) {
      Get.back();
    } else {
      Get.offAllNamed(AppRoutes.home);
    }
  }
}