import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/academic/section_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

/// Custom exception so the UI layer always gets a real, specific message
/// instead of a generic hardcoded string.
class SectionException implements Exception {
  final String message;
  SectionException(this.message);

  @override
  String toString() => message;
}

class SectionService {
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
  /// human-readable SectionException instead of a generic caught error.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SocketException {
      throw SectionException('Internet connection nei, check kore abar try koro');
    } on http.ClientException {
      throw SectionException('Network error, abar try koro');
    } on FormatException {
      throw SectionException('Server theke bhul format e data eshece');
    } on SectionException {
      rethrow;
    } catch (e) {
      throw SectionException('Kichu ekta bhul hoyeche: $e');
    }
  }

  Future<List<SectionModel>> getSections({String search = ''}) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/academic/sections').replace(
        queryParameters: search.isEmpty ? null : {'search': search},
      );

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List sections = data['data'] ?? [];
        return sections
            .map((e) => SectionModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      throw SectionException(_extractError(response));
    });
  }

  Future<SectionModel> getSection(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/academic/sections/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return SectionModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw SectionException(_extractError(response));
    });
  }

  Future<SectionModel> createSection(SectionModel section) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.post(
        Uri.parse('$prefix/academic/sections'),
        headers: ApiConfig.headers(token),
        body: jsonEncode(section.toPayload()),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return SectionModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw SectionException(_extractError(response));
    });
  }

  Future<SectionModel> updateSection(int id, SectionModel section) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.put(
        Uri.parse('$prefix/academic/sections/$id'),
        headers: ApiConfig.headers(token),
        body: jsonEncode(section.toPayload()),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return SectionModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw SectionException(_extractError(response));
    });
  }

  Future<void> deleteSection(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.delete(
        Uri.parse('$prefix/academic/sections/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode != 200) {
        throw SectionException(_extractError(response));
      }
    });
  }
}