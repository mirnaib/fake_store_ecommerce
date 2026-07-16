import 'package:get/get.dart';
import '../../data/services/storage_service.dart';
import '../../routes/app_routes.dart';

/// Central place to gate access to features that require an active
/// user session. If the user is a guest (no token saved), they're
/// redirected to GuestAccessView instead of the protected screen.
class AuthGuard {
  AuthGuard._();

  static bool get isAuthenticated => Get.find<StorageService>().hasToken;

  /// Navigates to [routeName] if authenticated, otherwise shows the
  /// Guest Access screen with a message tailored to [featureName].
  static void requireAuth({
    required String featureName,
    required String routeName,
    Object? arguments,
    String? message,
  }) {
    if (isAuthenticated) {
      Get.toNamed(routeName, arguments: arguments);
    } else {
      Get.toNamed(
        AppRoutes.guestAccess,
        arguments: {
          'featureName': featureName,
          'message': message,
        },
      );
    }
  }
}