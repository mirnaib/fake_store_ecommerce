import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../../data/models/address_model.dart';

/// Manages saved shipping/delivery addresses, persisted locally
/// with get_storage.
class AddressController extends GetxController {
  final GetStorage _box = GetStorage();
  static const String _addressesKey = 'SAVED_ADDRESSES';

  final RxList<AddressModel> addresses = <AddressModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadAddresses();
  }

  void addAddress({
    required String label,
    required String fullName,
    required String phone,
    required String addressLine,
    required String city,
    required String state,
    required String zipCode,
  }) {
    final newAddress = AddressModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      label: label,
      fullName: fullName,
      phone: phone,
      addressLine: addressLine,
      city: city,
      state: state,
      zipCode: zipCode,
      isDefault: addresses.isEmpty,
    );

    addresses.add(newAddress);
    _saveAddresses();
  }

  void removeAddress(String id) {
    addresses.removeWhere((a) => a.id == id);
    _saveAddresses();
  }

  void setDefaultAddress(String id) {
    addresses.value = addresses.map((a) {
      return a.copyWith(isDefault: a.id == id);
    }).toList();
    _saveAddresses();
  }

  void _saveAddresses() {
    final data = addresses.map((a) => a.toJson()).toList();
    _box.write(_addressesKey, jsonEncode(data));
  }

  void _loadAddresses() {
    final raw = _box.read<String>(_addressesKey);
    if (raw == null) return;

    try {
      final List decoded = jsonDecode(raw);
      addresses.value =
          decoded.map((e) => AddressModel.fromJson(e)).toList();
    } catch (_) {
      addresses.clear();
    }
  }
}