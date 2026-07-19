import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/academic/class_schedule_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

class ClassScheduleException implements Exception {
  final String message;
  ClassScheduleException(this.message);

  @override
  String toString() => message;
}

class ClassScheduleService {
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
      throw ClassScheduleException('Internet connection nei, check kore abar try koro');
    } on http.ClientException {
      throw ClassScheduleException('Network error, abar try koro');
    } on FormatException {
      throw ClassScheduleException('Server theke bhul format e data eshece');
    } on ClassScheduleException {
      rethrow;
    } catch (e) {
      throw ClassScheduleException('Kichu ekta bhul hoyeche: $e');
    }
  }

  Future<List<ScheduleClassOption>> getClasses() {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/academic/class-schedules/classes'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List rawList = data['data'] ?? [];
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(ScheduleClassOption.fromJson)
            .toList();
      }

      throw ClassScheduleException(_extractError(response));
    });
  }

  Future<List<ScheduleSectionOption>> getSections(int classId) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/academic/class-schedules/sections')
          .replace(queryParameters: {'class_id': classId.toString()});

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List rawList = data['data'] ?? [];
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(ScheduleSectionOption.fromJson)
            .toList();
      }

      throw ClassScheduleException(_extractError(response));
    });
  }

  /// sectionId: null -> class-wide (no section), -1 -> "all sections",
  /// any other value -> that specific section id.
  Future<ClassScheduleFormData> getSubjectsAndTeachers({
    required int classId,
    int? sectionId,
    bool allSections = false,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final queryParameters = <String, String>{'class_id': classId.toString()};
      if (allSections) {
        queryParameters['section_id'] = 'all';
      } else if (sectionId != null) {
        queryParameters['section_id'] = sectionId.toString();
      }

      final uri = Uri.parse('$prefix/academic/class-schedules/subjects')
          .replace(queryParameters: queryParameters);

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ClassScheduleFormData.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ClassScheduleException(_extractError(response));
    });
  }

  Future<DaySchedule> getDaySchedule({
    required int classId,
    int? sectionId,
    required String day,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final queryParameters = <String, String>{
        'class_id': classId.toString(),
        'day': day,
      };
      if (sectionId != null) {
        queryParameters['section_id'] = sectionId.toString();
      }

      final uri = Uri.parse('$prefix/academic/class-schedules')
          .replace(queryParameters: queryParameters);

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return DaySchedule.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ClassScheduleException(_extractError(response));
    });
  }

  Future<WeekSchedule> getWeekSchedule({
    required int classId,
    int? sectionId,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final queryParameters = <String, String>{'class_id': classId.toString()};
      if (sectionId != null) {
        queryParameters['section_id'] = sectionId.toString();
      }

      final uri = Uri.parse('$prefix/academic/class-schedules/week')
          .replace(queryParameters: queryParameters);

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return WeekSchedule.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ClassScheduleException(_extractError(response));
    });
  }

  Future<void> saveSchedule({
    required int classId,
    int? sectionId,
    required String day,
    required List<ScheduleRow> rows,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.post(
        Uri.parse('$prefix/academic/class-schedules'),
        headers: ApiConfig.headers(token),
        body: jsonEncode({
          'class_id': classId,
          'section_id': sectionId,
          'day': day,
          'rows': rows.map((r) => r.toJson()).toList(),
        }),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ClassScheduleException(_extractError(response));
      }
    });
  }
}