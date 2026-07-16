import 'package:get/get.dart';

class ApiProvider extends GetConnect {
  @override
  void onInit() {
    httpClient.baseUrl = 'https://fakestoreapi.com';
    httpClient.timeout = const Duration(seconds: 15);
    httpClient.addRequestModifier<dynamic>((request) {
      request.headers['Content-Type'] = 'application/json';
      return request;
    });
    super.onInit();
  }

  // ---------------- AUTH ----------------

  Future<Response> login(String username, String password) {
    return post('/auth/login', {
      'username': username,
      'password': password,
    });
  }

  Future<Response> getUserByUsername(String username) async {
    // FakeStoreAPI has no "get by username" filter, so fetch all users
    // and resolve the match client-side.
    return get('/users');
  }

  Future<Response> getUserById(int id) {
    return get('/users/$id');
  }

  Future<Response> registerUser(Map<String, dynamic> body) {
    return post('/users', body);
  }

  Future<Response> updateUser(int id, Map<String, dynamic> body) {
    return put('/users/$id', body);
  }

  // ---------------- PRODUCTS ----------------

  Future<Response> getAllProducts() {
    return get('/products');
  }

  Future<Response> getProductById(int id) {
    return get('/products/$id');
  }

  Future<Response> getCategories() {
    return get('/products/categories');
  }

  Future<Response> getProductsByCategory(String category) {
    return get('/products/category/$category');
  }
}