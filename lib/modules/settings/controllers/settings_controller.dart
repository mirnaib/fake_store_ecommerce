import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Manages app-wide preferences (theme + notification toggles),
/// persisted locally and applied globally through GetX.
class SettingsController extends GetxController {
  final GetStorage _box = GetStorage();

  static const String _notificationsKey = 'PREF_NOTIFICATIONS_ENABLED';
  static const String _darkModeKey = 'PREF_DARK_MODE_ENABLED';
  static const String _promoEmailsKey = 'PREF_PROMO_EMAILS_ENABLED';

  final RxBool notificationsEnabled = true.obs;
  final RxBool darkModeEnabled = false.obs;
  final RxBool promoEmailsEnabled = false.obs;

  @override
  void onInit() {
    super.onInit();
    notificationsEnabled.value = _box.read<bool>(_notificationsKey) ?? true;
    darkModeEnabled.value = _box.read<bool>(_darkModeKey) ?? false;
    promoEmailsEnabled.value = _box.read<bool>(_promoEmailsKey) ?? false;
  }

  /// Reads the persisted theme preference synchronously. Used by
  /// main.dart before GetMaterialApp is built, so the correct theme
  /// applies from the very first frame.
  static ThemeMode getInitialThemeMode() {
    final box = GetStorage();
    final isDark = box.read<bool>(_darkModeKey) ?? false;
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
    _box.write(_notificationsKey, value);
  }

  void toggleDarkMode(bool value) {
    darkModeEnabled.value = value;
    _box.write(_darkModeKey, value);
    Get.changeThemeMode(value ? ThemeMode.dark : ThemeMode.light);
  }

  void togglePromoEmails(bool value) {
    promoEmailsEnabled.value = value;
    _box.write(_promoEmailsKey, value);
  }
}