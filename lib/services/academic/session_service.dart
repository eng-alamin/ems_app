import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/academic/session_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

/// Custom exception so the UI layer always gets a real, specific message
/// instead of a generic hardcoded string.
class SessionException implements Exception {
  final String message;
  SessionException(this.message);

  @override
  String toString() => message;
}

class SessionService {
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
  /// human-readable SessionException instead of a generic caught error.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SocketException {
      throw SessionException('Internet connection nei, check kore abar try koro');
    } on http.ClientException {
      throw SessionException('Network error, abar try koro');
    } on FormatException {
      throw SessionException('Server theke bhul format e data eshece');
    } on SessionException {
      rethrow;
    } catch (e) {
      throw SessionException('Kichu ekta bhul hoyeche: $e');
    }
  }

  Future<List<SessionModel>> getSessions({String search = ''}) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/academic/sessions').replace(
        queryParameters: search.isEmpty ? null : {'search': search},
      );

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List sessions = data['data'] ?? [];
        return sessions
            .map((e) => SessionModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      throw SessionException(_extractError(response));
    });
  }

  Future<SessionModel> getSession(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/academic/sessions/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return SessionModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw SessionException(_extractError(response));
    });
  }

  Future<SessionModel> createSession(SessionModel session) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.post(
        Uri.parse('$prefix/academic/sessions'),
        headers: ApiConfig.headers(token),
        body: jsonEncode(session.toPayload()),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return SessionModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw SessionException(_extractError(response));
    });
  }

  Future<SessionModel> updateSession(int id, SessionModel session) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.put(
        Uri.parse('$prefix/academic/sessions/$id'),
        headers: ApiConfig.headers(token),
        body: jsonEncode(session.toPayload()),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return SessionModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw SessionException(_extractError(response));
    });
  }

  Future<void> deleteSession(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.delete(
        Uri.parse('$prefix/academic/sessions/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode != 200) {
        throw SessionException(_extractError(response));
      }
    });
  }
}