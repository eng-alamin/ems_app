import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/sale_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

/// Custom exception so the UI layer can always show a real, specific
/// message instead of a generic hardcoded string.
class SaleException implements Exception {
  final String message;
  SaleException(this.message);

  @override
  String toString() => message;
}

class SaleService {
  final AuthService _authService = AuthService();

  String _extractError(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
    } catch (_) {
      // Body was not valid JSON (e.g. HTML error page from server) —
      // fall through to a status-code based message below.
    }
    return 'Server error (status ${response.statusCode})';
    // ^ e.g. happens when backend returns 500 with an HTML error page
    // instead of JSON — you now see the real status code, not a silent
    // generic message.
  }

  /// Wraps every network call so any low-level failure (no internet,
  /// timeout, invalid JSON, unexpected shape) becomes a clear,
  /// human-readable SaleException instead of a generic caught error.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SocketException {
      throw SaleException('Internet connection nei, check kore abar try koro');
    } on http.ClientException {
      throw SaleException('Network error, abar try koro');
    } on FormatException {
      throw SaleException('Server theke bhul format e data eshece');
    } on SaleException {
      rethrow;
    } catch (e) {
      throw SaleException('Kichu ekta bhul hoyeche: $e');
    }
  }

  Future<List<SaleModel>> getSales({String search = ''}) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/inventory/sales').replace(
        queryParameters: search.isEmpty ? null : {'search': search},
      );

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List sales = data['data'] ?? [];
        return sales
            .map((e) => SaleModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      throw SaleException(_extractError(response));
    });
  }

  Future<SaleModel> getSale(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/inventory/sales/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return SaleModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw SaleException(_extractError(response));
    });
  }

  /// role o classId dile shei onujayi filtered "Sale To" dropdown ashe,
  /// dutoi na dile khali categories/classes/next_bill_no ashe (Add mode-e
  /// prothom load-er jonno).
  Future<SaleFormData> getFormData({String role = '', int? classId}) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/inventory/sales/form-data').replace(
        queryParameters: {
          if (role.isNotEmpty) 'role': role,
          if (classId != null) 'class_id': classId.toString(),
        },
      );

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return SaleFormData.fromJson(data as Map<String, dynamic>);
      }

      throw SaleException(_extractError(response));
    });
  }

  Future<void> createSale(Map<String, dynamic> payload) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.post(
        Uri.parse('$prefix/inventory/sales'),
        headers: ApiConfig.headers(token),
        body: jsonEncode(payload),
      );

      if (response.statusCode != 201) {
        throw SaleException(_extractError(response));
      }
    });
  }

  Future<void> updateSale(int id, Map<String, dynamic> payload) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.put(
        Uri.parse('$prefix/inventory/sales/$id'),
        headers: ApiConfig.headers(token),
        body: jsonEncode(payload),
      );

      if (response.statusCode != 200) {
        throw SaleException(_extractError(response));
      }
    });
  }

  Future<void> deleteSale(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.delete(
        Uri.parse('$prefix/inventory/sales/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode != 200) {
        throw SaleException(_extractError(response));
      }
    });
  }
}