import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/academic/class_assign_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

/// Custom exception so the UI layer always gets a real, specific message
/// instead of a generic hardcoded string.
class ClassAssignException implements Exception {
  final String message;
  ClassAssignException(this.message);

  @override
  String toString() => message;
}

class ClassAssignService {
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

  /// Wraps every network call so any low-level failure (no internet,
  /// timeout, invalid JSON, unexpected shape) becomes a clear,
  /// human-readable ClassAssignException instead of a generic caught error.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SocketException {
      throw ClassAssignException('Internet connection nei, check kore abar try koro');
    } on http.ClientException {
      throw ClassAssignException('Network error, abar try koro');
    } on FormatException {
      throw ClassAssignException('Server theke bhul format e data eshece');
    } on ClassAssignException {
      rethrow;
    } catch (e) {
      throw ClassAssignException('Kichu ekta bhul hoyeche: $e');
    }
  }

  Future<List<ClassAssignModel>> getClassAssigns() {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/academic/class-assigns');
      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List rawList = data['data'] ?? [];
        return rawList
            .whereType<Map<String, dynamic>>()
            .map(ClassAssignModel.fromJson)
            .toList();
      }

      throw ClassAssignException(_extractError(response));
    });
  }

  Future<ClassAssignModel> getClassAssign(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/academic/class-assigns/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ClassAssignModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ClassAssignException(_extractError(response));
    });
  }

  Future<ClassAssignFormData> getFormData() {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/academic/class-assigns/form-data'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ClassAssignFormData.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ClassAssignException(_extractError(response));
    });
  }

  Map<String, dynamic> _buildBody(
    int classId,
    int? sectionId,
    Map<int, int?> subjectTeacherMap,
  ) {
    return {
      'class_id': classId,
      'section_id': sectionId,
      'subjects': subjectTeacherMap.entries
          .map((entry) => {
                'subject_id': entry.key,
                'teacher_id': entry.value,
              })
          .toList(),
    };
  }

  Future<ClassAssignModel> createClassAssign({
    required int classId,
    int? sectionId,
    required Map<int, int?> subjectTeacherMap,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.post(
        Uri.parse('$prefix/academic/class-assigns'),
        headers: ApiConfig.headers(token),
        body: jsonEncode(_buildBody(classId, sectionId, subjectTeacherMap)),
      );

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return ClassAssignModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ClassAssignException(_extractError(response));
    });
  }

  Future<ClassAssignModel> updateClassAssign({
    required int id,
    required int classId,
    int? sectionId,
    required Map<int, int?> subjectTeacherMap,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.put(
        Uri.parse('$prefix/academic/class-assigns/$id'),
        headers: ApiConfig.headers(token),
        body: jsonEncode(_buildBody(classId, sectionId, subjectTeacherMap)),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ClassAssignModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ClassAssignException(_extractError(response));
    });
  }

  Future<void> deleteClassAssign(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.delete(
        Uri.parse('$prefix/academic/class-assigns/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode != 200) {
        throw ClassAssignException(_extractError(response));
      }
    });
  }
}