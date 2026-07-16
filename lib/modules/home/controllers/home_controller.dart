import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/product_model.dart';
import '../../../data/providers/api_provider.dart';

class HomeController extends GetxController {
  final ApiProvider _apiProvider = Get.find<ApiProvider>();

  final RxBool isLoading = false.obs;
  final RxBool isCategoryLoading = false.obs;

  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxList<ProductModel> filteredProducts = <ProductModel>[].obs;
  final RxList<String> categories = <String>[].obs;

  final RxString activeCategory = 'all'.obs;
  final RxString searchQuery = ''.obs;

  final searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      isLoading.value = true;
      final response = await _apiProvider.getAllProducts();

      if (response.statusCode == 200 && response.body is List) {
        final List data = response.body;
        products.value =
            data.map((json) => ProductModel.fromJson(json)).toList();
        _applyFilters();
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchCategories() async {
    try {
      isCategoryLoading.value = true;
      final response = await _apiProvider.getCategories();

      if (response.statusCode == 200 && response.body is List) {
        final List data = response.body;
        categories.value = ['all', ...data.map((e) => e.toString())];
      }
    } finally {
      isCategoryLoading.value = false;
    }
  }

  Future<void> refreshData() async {
    await Future.wait([fetchProducts(), fetchCategories()]);
  }

  void selectCategory(String category) {
    activeCategory.value = category;
    _applyFilters();
  }

  void onSearchChanged(String query) {
    searchQuery.value = query;
    _applyFilters();
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    _applyFilters();
  }

  void _applyFilters() {
    var result = products.toList();

    if (activeCategory.value != 'all') {
      result = result
          .where((p) =>
      p.category.toLowerCase() == activeCategory.value.toLowerCase())
          .toList();
    }

    if (searchQuery.value.trim().isNotEmpty) {
      final query = searchQuery.value.trim().toLowerCase();
      result =
          result.where((p) => p.title.toLowerCase().contains(query)).toList();
    }

    filteredProducts.value = result;
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}