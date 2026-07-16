import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/employee/designation_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

/// Custom exception so the UI layer always gets a real, specific message
/// instead of a generic hardcoded string.
class DesignationException implements Exception {
  final String message;
  DesignationException(this.message);

  @override
  String toString() => message;
}

class DesignationService {
  final AuthService _authService = AuthService();

  String _extractError(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
    } catch (_) {
      // Body was not valid JSON (e.g. HTML error page) — fall through.
    }
    return 'Server error (status ${response.statusCode})';
  }

  /// Wraps every network call so any low-level failure (no internet,
  /// timeout, invalid JSON, unexpected shape) becomes a clear,
  /// human-readable DesignationException instead of a generic caught error.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SocketException {
      throw DesignationException('Internet connection nei, check kore abar try koro');
    } on http.ClientException {
      throw DesignationException('Network error, abar try koro');
    } on FormatException {
      throw DesignationException('Server theke bhul format e data eshece');
    } on DesignationException {
      rethrow;
    } catch (e) {
      throw DesignationException('Kichu ekta bhul hoyeche: $e');
    }
  }

  Future<List<DesignationModel>> getDesignations({String search = ''}) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/employee/designations').replace(
        queryParameters: search.isEmpty ? null : {'search': search},
      );

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List designations = data['data'] ?? [];
        return designations
            .map((e) => DesignationModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      throw DesignationException(_extractError(response));
    });
  }

  Future<DesignationModel> getDesignation(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/employee/designations/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return DesignationModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw DesignationException(_extractError(response));
    });
  }

  Future<DesignationModel> createDesignation(String name) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.post(
        Uri.parse('$prefix/employee/designations'),
        headers: ApiConfig.headers(token),
        body: jsonEncode({'name': name}),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return DesignationModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw DesignationException(_extractError(response));
    });
  }

  Future<DesignationModel> updateDesignation(int id, String name) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.put(
        Uri.parse('$prefix/employee/designations/$id'),
        headers: ApiConfig.headers(token),
        body: jsonEncode({'name': name}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return DesignationModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw DesignationException(_extractError(response));
    });
  }

  Future<void> deleteDesignation(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.delete(
        Uri.parse('$prefix/employee/designations/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode != 200) {
        throw DesignationException(_extractError(response));
      }
    });
  }
}