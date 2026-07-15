import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/category_model.dart';
import 'auth_service.dart';

class CategoryService {
  final AuthService _authService = AuthService();

  Future<List<CategoryModel>> getCategories() async {
    final token = await _authService.getToken();

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/inventory/categories'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List categories = data['data'];
      return categories.map((e) => CategoryModel.fromJson(e)).toList();
    }

    throw Exception('Failed to load categories');
  }

  Future<void> createCategory(String name) async {
    final token = await _authService.getToken();

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/inventory/categories'),
      headers: ApiConfig.headers(token),
      body: jsonEncode({'name': name}),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create category');
    }
  }

  Future<void> updateCategory(int id, String name) async {
    final token = await _authService.getToken();

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/inventory/categories/$id'),
      headers: ApiConfig.headers(token),
      body: jsonEncode({'name': name}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update category');
    }
  }

  Future<void> deleteCategory(int id) async {
    final token = await _authService.getToken();

    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/inventory/categories/$id'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete category');
    }
  }
}