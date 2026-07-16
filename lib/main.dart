import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'core/theme/app_theme.dart';
import 'data/providers/api_provider.dart';
import 'data/services/storage_service.dart';
import 'modules/cart/controllers/cart_controller.dart';
import 'modules/favorites/controllers/favorites_controller.dart';
import 'modules/settings/controllers/settings_controller.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Get.putAsync<StorageService>(() => StorageService().init());
  Get.put<ApiProvider>(ApiProvider(), permanent: true);

  Get.put<CartController>(CartController(), permanent: true);
  Get.put<FavoritesController>(FavoritesController(), permanent: true);

  // SettingsController still handles Dark Mode + notification prefs.
  // Localization has been fully removed from the app.
  Get.put<SettingsController>(SettingsController(), permanent: true);

  final initialThemeMode = SettingsController.getInitialThemeMode();

  runApp(
    MyApp(
      initialRoute: AppRoutes.home,
      initialThemeMode: initialThemeMode,
    ),
  );
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  final ThemeMode initialThemeMode;

  const MyApp({
    super.key,
    required this.initialRoute,
    required this.initialThemeMode,
  });

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'FakeStore E-commerce',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: initialThemeMode,
      initialRoute: initialRoute,
      getPages: AppPages.pages,
      defaultTransition: Transition.cupertino,
    );
  }
}