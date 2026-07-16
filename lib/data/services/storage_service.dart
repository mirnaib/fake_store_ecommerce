import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../models/user_model.dart';

/// Handles local persistence. Sensitive data (auth token) is stored
/// encrypted via flutter_secure_storage. Non-sensitive data (cached
/// user profile) uses get_storage for fast synchronous reads.
class StorageService extends GetxService {
  final GetStorage _box = GetStorage();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static const String _tokenKey = 'AUTH_TOKEN';
  static const String _userKey = 'AUTH_USER';

  // In-memory cache of the token, populated once at init() so that
  // hasToken/getToken can remain synchronous for the rest of the app
  // (secure storage reads are inherently async).
  String? _cachedToken;

  Future<StorageService> init() async {
    await GetStorage.init();
    _cachedToken = await _secureStorage.read(key: _tokenKey);
    return this;
  }

  // ---------------- TOKEN (SECURE) ----------------

  Future<void> saveToken(String token) async {
    await _secureStorage.write(key: _tokenKey, value: token);
    _cachedToken = token;
  }

  String? getToken() => _cachedToken;

  bool get hasToken => _cachedToken != null && _cachedToken!.isNotEmpty;

  // ---------------- USER PROFILE (NON-SENSITIVE) ----------------

  Future<void> saveUser(UserModel user) async {
    await _box.write(_userKey, jsonEncode(user.toJson()));
  }

  UserModel? getUser() {
    final raw = _box.read<String>(_userKey);
    if (raw == null) return null;
    return UserModel.fromJson(jsonDecode(raw));
  }

  // ---------------- SESSION ----------------

  Future<void> clearSession() async {
    await _secureStorage.delete(key: _tokenKey);
    _cachedToken = null;
    await _box.remove(_userKey);
  }
}