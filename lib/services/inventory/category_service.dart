import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/category_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

class CategoryService {
  final AuthService _authService = AuthService();

  String _extractError(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
    } catch (_) {}
    return 'Kichu ekta bhul hoyeche';
  }

  Future<List<CategoryModel>> getCategories() async {
    final token = await _authService.getToken();
    final prefix = await ApiRouteHelper.rolePrefix();

    final response = await http.get(
      Uri.parse('$prefix/inventory/categories'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List categories = data['data'];
      return categories.map((e) => CategoryModel.fromJson(e)).toList();
    }

    throw Exception(_extractError(response));
  }

  Future<void> createCategory(String name) async {
    final token = await _authService.getToken();
    final prefix = await ApiRouteHelper.rolePrefix();

    final response = await http.post(
      Uri.parse('$prefix/inventory/categories'),
      headers: ApiConfig.headers(token),
      body: jsonEncode({'name': name}),
    );

    if (response.statusCode != 201) {
      throw Exception(_extractError(response));
    }
  }

  Future<void> updateCategory(int id, String name) async {
    final token = await _authService.getToken();
    final prefix = await ApiRouteHelper.rolePrefix();

    final response = await http.put(
      Uri.parse('$prefix/inventory/categories/$id'),
      headers: ApiConfig.headers(token),
      body: jsonEncode({'name': name}),
    );

    if (response.statusCode != 200) {
      throw Exception(_extractError(response));
    }
  }

  Future<void> deleteCategory(int id) async {
    final token = await _authService.getToken();
    final prefix = await ApiRouteHelper.rolePrefix();

    final response = await http.delete(
      Uri.parse('$prefix/inventory/categories/$id'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception(_extractError(response));
    }
  }
}
