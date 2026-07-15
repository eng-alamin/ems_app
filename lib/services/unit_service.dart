import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/unit_model.dart';
import 'auth_service.dart';

class UnitService {
  final AuthService _authService = AuthService();

  Future<List<UnitModel>> getUnits() async {
    final token = await _authService.getToken();

    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}/inventory/units'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List units = data['data']; // paginate() -> 'data' key তে list থাকে
      return units.map((e) => UnitModel.fromJson(e)).toList();
    }

    throw Exception('Failed to load units');
  }

  Future<void> createUnit(String name) async {
    final token = await _authService.getToken();

    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/inventory/units'),
      headers: ApiConfig.headers(token),
      body: jsonEncode({'name': name}),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create unit');
    }
  }

  Future<void> updateUnit(int id, String name) async {
    final token = await _authService.getToken();

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/inventory/units/$id'),
      headers: ApiConfig.headers(token),
      body: jsonEncode({'name': name}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update unit');
    }
  }

  Future<void> deleteUnit(int id) async {
    final token = await _authService.getToken();

    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}/inventory/units/$id'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete unit');
    }
  }
}