import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/product_model.dart';
import 'auth_service.dart';

class ProductService {
  final AuthService _authService = AuthService();

  Future<List<ProductModel>> getProducts() async {
    final token = await _authService.getToken();

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/inventory/products'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List products = data['data'];
      return products.map((e) => ProductModel.fromJson(e)).toList();
    }

    throw Exception('Failed to load products');
  }

  // Dropdown এর জন্য category + unit একসাথে আনে
  Future<Map<String, List<DropdownItem>>> getFormData() async {
    final token = await _authService.getToken();

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/inventory/products/form-data'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return {
        'categories': (data['categories'] as List)
            .map((e) => DropdownItem.fromJson(e))
            .toList(),
        'units': (data['units'] as List)
            .map((e) => DropdownItem.fromJson(e))
            .toList(),
      };
    }

    throw Exception('Failed to load form data');
  }

  Future<void> createProduct(Map<String, dynamic> payload) async {
    final token = await _authService.getToken();

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/inventory/products'),
      headers: ApiConfig.headers(token),
      body: jsonEncode(payload),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create product: ${response.body}');
    }
  }

  Future<void> updateProduct(int id, Map<String, dynamic> payload) async {
    final token = await _authService.getToken();

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/inventory/products/$id'),
      headers: ApiConfig.headers(token),
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update product: ${response.body}');
    }
  }

  Future<void> deleteProduct(int id) async {
    final token = await _authService.getToken();

    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/inventory/products/$id'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete product');
    }
  }
}