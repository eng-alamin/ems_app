import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/purchase_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

class PurchaseService {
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

  Future<List<PurchaseModel>> getPurchases() async {
    final token = await _authService.getToken();
    final prefix = await ApiRouteHelper.rolePrefix();

    final response = await http.get(
      Uri.parse('$prefix/inventory/purchases'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List purchases = data['data'];
      return purchases.map((e) => PurchaseModel.fromJson(e)).toList();
    }

    throw Exception(_extractError(response));
  }

  Future<PurchaseModel> getPurchase(int id) async {
    final token = await _authService.getToken();
    final prefix = await ApiRouteHelper.rolePrefix();

    final response = await http.get(
      Uri.parse('$prefix/inventory/purchases/$id'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return PurchaseModel.fromJson(data['data']);
    }

    throw Exception(_extractError(response));
  }

  Future<PurchaseFormData> getFormData() async {
    final token = await _authService.getToken();
    final prefix = await ApiRouteHelper.rolePrefix();

    final response = await http.get(
      Uri.parse('$prefix/inventory/purchases/form-data'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return PurchaseFormData.fromJson(data);
    }

    throw Exception(_extractError(response));
  }

  Future<void> createPurchase(Map<String, dynamic> payload) async {
    final token = await _authService.getToken();
    final prefix = await ApiRouteHelper.rolePrefix();

    final response = await http.post(
      Uri.parse('$prefix/inventory/purchases'),
      headers: ApiConfig.headers(token),
      body: jsonEncode(payload),
    );

    if (response.statusCode != 201) {
      throw Exception(_extractError(response));
    }
  }

  Future<void> updatePurchase(int id, Map<String, dynamic> payload) async {
    final token = await _authService.getToken();
    final prefix = await ApiRouteHelper.rolePrefix();

    final response = await http.put(
      Uri.parse('$prefix/inventory/purchases/$id'),
      headers: ApiConfig.headers(token),
      body: jsonEncode(payload),
    );

    if (response.statusCode != 200) {
      throw Exception(_extractError(response));
    }
  }

  Future<void> deletePurchase(int id) async {
    final token = await _authService.getToken();
    final prefix = await ApiRouteHelper.rolePrefix();

    final response = await http.delete(
      Uri.parse('$prefix/inventory/purchases/$id'),
      headers: ApiConfig.headers(token),
    );

    if (response.statusCode != 200) {
      throw Exception(_extractError(response));
    }
  }
}