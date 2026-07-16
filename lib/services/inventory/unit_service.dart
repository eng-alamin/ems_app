import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/unit_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

class UnitService {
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

  Future<List<UnitModel>> getUnits() async {
    final token = await _authService.getToken();
    final prefix = await ApiRouteHelper.rolePrefix();

    final response = await http.get(
      Uri.parse('$prefix/inventory/units'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List units = data['data'];
      return units.map((e) => UnitModel.fromJson(e)).toList();
    }

    throw Exception(_extractError(response));
  }

  Future<void> createUnit(String name) async {
    final token = await _authService.getToken();
    final prefix = await ApiRouteHelper.rolePrefix();

    final response = await http.post(
      Uri.parse('$prefix/inventory/units'),
      headers: ApiConfig.headers(token),
      body: jsonEncode({'name': name}),
    );

    if (response.statusCode != 201) {
      throw Exception(_extractError(response));
    }
  }

  Future<void> updateUnit(int id, String name) async {
    final token = await _authService.getToken();
    final prefix = await ApiRouteHelper.rolePrefix();

    final response = await http.put(
      Uri.parse('$prefix/inventory/units/$id'),
      headers: ApiConfig.headers(token),
      body: jsonEncode({'name': name}),
    );

    if (response.statusCode != 200) {
      throw Exception(_extractError(response));
    }
  }

  Future<void> deleteUnit(int id) async {
    final token = await _authService.getToken();
    final prefix = await ApiRouteHelper.rolePrefix();

    final response = await http.delete(
      Uri.parse('$prefix/inventory/units/$id'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception(_extractError(response));
    }
  }
}
