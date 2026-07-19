import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/student/student_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

class StudentException implements Exception {
  final String message;
  StudentException(this.message);

  @override
  String toString() => message;
}

class StudentService {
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
    } on StudentException {
      rethrow;
    } catch (e) {
      throw StudentException('Kichu ekta bhul hoyeche: $e');
    }
  }

  Future<StudentPaginatedResult> getStudents({
    String search = '',
    int? classId,
    int? sectionId,
    int page = 1,
    int perPage = 20,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/students').replace(queryParameters: {
        if (search.isNotEmpty) 'search': search,
        if (classId != null) 'class_id': classId.toString(),
        if (sectionId != null) 'section_id': sectionId.toString(),
        'page': page.toString(),
        'per_page': perPage.toString(),
      });

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List rawList = data['data'] ?? [];
        final meta = data['meta'] as Map<String, dynamic>? ?? {};

        return StudentPaginatedResult(
          students: rawList
              .whereType<Map<String, dynamic>>()
              .map(StudentModel.fromJson)
              .toList(),
          currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
          lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
          total: (meta['total'] as num?)?.toInt() ?? 0,
        );
      }

      throw StudentException(_extractError(response));
    });
  }

  Future<StudentModel> getStudent(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/students/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return StudentModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw StudentException(_extractError(response));
    });
  }

  Future<void> updateStudentStatus({
    required int id,
    required String status,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.patch(
        Uri.parse('$prefix/students/$id/status'),
        headers: ApiConfig.headers(token),
        body: jsonEncode({'status': status}),
      );

      if (response.statusCode != 200) {
        throw StudentException(_extractError(response));
      }
    });
  }

  Future<void> deleteStudent(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.delete(
        Uri.parse('$prefix/students/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode != 200) {
        throw StudentException(_extractError(response));
      }
    });
  }
}