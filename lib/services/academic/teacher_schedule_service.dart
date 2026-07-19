import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/academic/teacher_schedule_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

class TeacherScheduleException implements Exception {
  final String message;
  TeacherScheduleException(this.message);

  @override
  String toString() => message;
}

class TeacherScheduleService {
  final AuthService _authService = AuthService();

  String _extractError(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      if (data is Map && data['errors'] is Map) {
        final errors = data['errors'] as Map;
        if (errors.isNotEmpty) {
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            return firstError.first.toString();
          }
        }
      }
    } catch (_) {
      // Body was not valid JSON (e.g. HTML error page) — fall through.
    }
    return 'Server error (status ${response.statusCode})';
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SocketException {
      throw TeacherScheduleException('Internet connection nei, check kore abar try koro');
    } on http.ClientException {
      throw TeacherScheduleException('Network error, abar try koro');
    } on FormatException {
      throw TeacherScheduleException('Server theke bhul format e data eshece');
    } on TeacherScheduleException {
      rethrow;
    } catch (e) {
      throw TeacherScheduleException('Kichu ekta bhul hoyeche: $e');
    }
  }

  Future<List<TeacherOption>> getTeachers() {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/academic/teacher-schedules/teachers'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List rawList = data['data'] ?? [];
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(TeacherOption.fromJson)
            .toList();
      }

      throw TeacherScheduleException(_extractError(response));
    });
  }

  Future<TeacherScheduleGrid> getSchedule({required int teacherId}) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/academic/teacher-schedules')
          .replace(queryParameters: {'teacher_id': teacherId.toString()});

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return TeacherScheduleGrid.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw TeacherScheduleException(_extractError(response));
    });
  }
}