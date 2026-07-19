import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/academic/class_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

/// Custom exception so the UI layer always gets a real, specific message
/// instead of a generic hardcoded string.
class ClassException implements Exception {
  final String message;
  ClassException(this.message);

  @override
  String toString() => message;
}

class ClassService {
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
  /// human-readable ClassException instead of a generic caught error.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SocketException {
      throw ClassException('Internet connection nei, check kore abar try koro');
    } on http.ClientException {
      throw ClassException('Network error, abar try koro');
    } on FormatException {
      throw ClassException('Server theke bhul format e data eshece');
    } on ClassException {
      rethrow;
    } catch (e) {
      throw ClassException('Kichu ekta bhul hoyeche: $e');
    }
  }

  Future<List<ClassModel>> getClasses({String search = ''}) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/academic/classes').replace(
        queryParameters: search.isEmpty ? null : {'search': search},
      );

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List classes = data['data'] ?? [];
        return classes
            .map((e) => ClassModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      throw ClassException(_extractError(response));
    });
  }

  Future<ClassModel> getClass(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/academic/classes/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ClassModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ClassException(_extractError(response));
    });
  }

  Future<ClassModel> createClass({
    required String name,
    int? numeric,
    required List<int> sectionIds,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.post(
        Uri.parse('$prefix/academic/classes'),
        headers: ApiConfig.headers(token),
        body: jsonEncode({
          'name': name,
          'numeric': numeric,
          'section_ids': sectionIds,
        }),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return ClassModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ClassException(_extractError(response));
    });
  }

  Future<ClassModel> updateClass(
    int id, {
    required String name,
    int? numeric,
    required List<int> sectionIds,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.put(
        Uri.parse('$prefix/academic/classes/$id'),
        headers: ApiConfig.headers(token),
        body: jsonEncode({
          'name': name,
          'numeric': numeric,
          'section_ids': sectionIds,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ClassModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ClassException(_extractError(response));
    });
  }

  Future<void> deleteClass(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.delete(
        Uri.parse('$prefix/academic/classes/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode != 200) {
        throw ClassException(_extractError(response));
      }
    });
  }
}