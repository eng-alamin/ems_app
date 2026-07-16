import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/employee/department_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

/// Custom exception so the UI layer always gets a real, specific message
/// instead of a generic hardcoded string.
class DepartmentException implements Exception {
  final String message;
  DepartmentException(this.message);

  @override
  String toString() => message;
}

class DepartmentService {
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
  /// human-readable DepartmentException instead of a generic caught error.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SocketException {
      throw DepartmentException('Internet connection nei, check kore abar try koro');
    } on http.ClientException {
      throw DepartmentException('Network error, abar try koro');
    } on FormatException {
      throw DepartmentException('Server theke bhul format e data eshece');
    } on DepartmentException {
      rethrow;
    } catch (e) {
      throw DepartmentException('Kichu ekta bhul hoyeche: $e');
    }
  }

  Future<List<DepartmentModel>> getDepartments({String search = ''}) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/employee/departments').replace(
        queryParameters: search.isEmpty ? null : {'search': search},
      );

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List departments = data['data'] ?? [];
        return departments
            .map((e) => DepartmentModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      throw DepartmentException(_extractError(response));
    });
  }

  Future<DepartmentModel> getDepartment(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/employee/departments/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return DepartmentModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw DepartmentException(_extractError(response));
    });
  }

  Future<DepartmentModel> createDepartment(String name) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.post(
        Uri.parse('$prefix/employee/departments'),
        headers: ApiConfig.headers(token),
        body: jsonEncode({'name': name}),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return DepartmentModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw DepartmentException(_extractError(response));
    });
  }

  Future<DepartmentModel> updateDepartment(int id, String name) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.put(
        Uri.parse('$prefix/employee/departments/$id'),
        headers: ApiConfig.headers(token),
        body: jsonEncode({'name': name}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return DepartmentModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw DepartmentException(_extractError(response));
    });
  }

  Future<void> deleteDepartment(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.delete(
        Uri.parse('$prefix/employee/departments/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode != 200) {
        throw DepartmentException(_extractError(response));
      }
    });
  }
}