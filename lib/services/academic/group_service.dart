import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/academic/group_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

/// Custom exception so the UI layer always gets a real, specific message
/// instead of a generic hardcoded string.
class GroupException implements Exception {
  final String message;
  GroupException(this.message);

  @override
  String toString() => message;
}

class GroupService {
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
  /// human-readable GroupException instead of a generic caught error.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SocketException {
      throw GroupException('Internet connection nei, check kore abar try koro');
    } on http.ClientException {
      throw GroupException('Network error, abar try koro');
    } on FormatException {
      throw GroupException('Server theke bhul format e data eshece');
    } on GroupException {
      rethrow;
    } catch (e) {
      throw GroupException('Kichu ekta bhul hoyeche: $e');
    }
  }

  Future<List<GroupModel>> getGroups({String search = ''}) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/academic/groups').replace(
        queryParameters: search.isEmpty ? null : {'search': search},
      );

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List groups = data['data'] ?? [];
        return groups
            .map((e) => GroupModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      throw GroupException(_extractError(response));
    });
  }

  Future<GroupModel> getGroup(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/academic/groups/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return GroupModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw GroupException(_extractError(response));
    });
  }

  Future<GroupModel> createGroup(String name) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.post(
        Uri.parse('$prefix/academic/groups'),
        headers: ApiConfig.headers(token),
        body: jsonEncode({'name': name}),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return GroupModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw GroupException(_extractError(response));
    });
  }

  Future<GroupModel> updateGroup(int id, String name) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.put(
        Uri.parse('$prefix/academic/groups/$id'),
        headers: ApiConfig.headers(token),
        body: jsonEncode({'name': name}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return GroupModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw GroupException(_extractError(response));
    });
  }

  Future<void> deleteGroup(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.delete(
        Uri.parse('$prefix/academic/groups/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode != 200) {
        throw GroupException(_extractError(response));
      }
    });
  }
}