import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/homework/homework_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

class HomeworkException implements Exception {
  final String message;
  HomeworkException(this.message);

  @override
  String toString() => message;
}

class HomeworkService {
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
    } on HomeworkException {
      rethrow;
    } catch (e) {
      throw HomeworkException('Kichu ekta bhul hoyeche: $e');
    }
  }

  Future<HomeworkPaginatedResult> getHomeworks({
    String search = '',
    int? classId,
    int? sectionId,
    int page = 1,
    int perPage = 20,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/homeworks').replace(queryParameters: {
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

        return HomeworkPaginatedResult(
          homeworks: rawList
              .whereType<Map<String, dynamic>>()
              .map(HomeworkModel.fromJson)
              .toList(),
          currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
          lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
          total: (meta['total'] as num?)?.toInt() ?? 0,
        );
      }

      throw HomeworkException(_extractError(response));
    });
  }

  Future<HomeworkModel> getHomework(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/homeworks/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return HomeworkModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw HomeworkException(_extractError(response));
    });
  }

  /// Add/Edit form-er jonno dropdown data. `classId`/`sectionId` dile
  /// respective sections/subjects list-o pawa jay (cascading dropdown).
  ///
  /// `sectionId` er value: null (kono section select hoyni), 'all'
  /// (All Sections select kora hoyeche), othoba numeric id string.
  Future<HomeworkFormData> getFormData({int? classId, String? sectionId}) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/homeworks/form-data').replace(
        queryParameters: {
          if (classId != null) 'class_id': classId.toString(),
          if (sectionId != null) 'section_id': sectionId,
        },
      );

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return HomeworkFormData.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw HomeworkException(_extractError(response));
    });
  }

  Map<String, String> _buildFields({
    required int classId,
    String? sectionId,
    required int subjectId,
    int? teacherId,
    required String title,
    required String description,
    required String homeworkDate,
    required String submissionDate,
    required bool publishedLater,
    String? scheduleDate,
    required bool sendSms,
    required String status,
  }) {
    return {
      'class_id': classId.toString(),
      if (sectionId != null) 'section_id': sectionId,
      'subject_id': subjectId.toString(),
      if (teacherId != null) 'teacher_id': teacherId.toString(),
      'title': title,
      'description': description,
      'homework_date': homeworkDate,
      'submission_date': submissionDate,
      'published_later': publishedLater ? '1' : '0',
      if (scheduleDate != null) 'schedule_date': scheduleDate,
      'send_sms': sendSms ? '1' : '0',
      'status': status,
    };
  }

  Future<HomeworkModel> _sendMultipart({
    required String method,
    required Uri uri,
    required String token,
    required Map<String, String> fields,
    File? attachment,
  }) async {
    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll(ApiConfig.headers(token)..remove('Content-Type'));
    request.fields.addAll(fields);

    // Laravel-e multipart diye PUT direct pathano jay na, tai
    // method-spoofing use kora hocche.
    if (method == 'PUT') {
      request.fields['_method'] = 'PUT';
    }

    if (attachment != null) {
      request.files.add(await http.MultipartFile.fromPath('attachment', attachment.path));
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return HomeworkModel.fromJson(data['data'] as Map<String, dynamic>);
    }

    throw HomeworkException(_extractError(response));
  }

  Future<HomeworkModel> createHomework({
    required int classId,
    String? sectionId,
    required int subjectId,
    int? teacherId,
    required String title,
    required String description,
    required String homeworkDate,
    required String submissionDate,
    required bool publishedLater,
    String? scheduleDate,
    File? attachment,
    required bool sendSms,
    required String status,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      if (token == null || token.isEmpty) {
        throw HomeworkException('Session expire hoye geche. Abar login koro.');
      }
      final prefix = await ApiRouteHelper.rolePrefix();

      final fields = _buildFields(
        classId: classId,
        sectionId: sectionId,
        subjectId: subjectId,
        teacherId: teacherId,
        title: title,
        description: description,
        homeworkDate: homeworkDate,
        submissionDate: submissionDate,
        publishedLater: publishedLater,
        scheduleDate: scheduleDate,
        sendSms: sendSms,
        status: status,
      );

      return _sendMultipart(
        method: 'POST',
        uri: Uri.parse('$prefix/homeworks'),
        token: token,
        fields: fields,
        attachment: attachment,
      );
    });
  }

  Future<HomeworkModel> updateHomework({
    required int id,
    required int classId,
    String? sectionId,
    required int subjectId,
    int? teacherId,
    required String title,
    required String description,
    required String homeworkDate,
    required String submissionDate,
    required bool publishedLater,
    String? scheduleDate,
    File? attachment,
    required bool sendSms,
    required String status,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      if (token == null || token.isEmpty) {
        throw HomeworkException('Session expire hoye geche. Abar login koro.');
      }
      final prefix = await ApiRouteHelper.rolePrefix();

      final fields = _buildFields(
        classId: classId,
        sectionId: sectionId,
        subjectId: subjectId,
        teacherId: teacherId,
        title: title,
        description: description,
        homeworkDate: homeworkDate,
        submissionDate: submissionDate,
        publishedLater: publishedLater,
        scheduleDate: scheduleDate,
        sendSms: sendSms,
        status: status,
      );

      return _sendMultipart(
        method: 'PUT',
        uri: Uri.parse('$prefix/homeworks/$id'),
        token: token,
        fields: fields,
        attachment: attachment,
      );
    });
  }

  Future<void> deleteHomework(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.delete(
        Uri.parse('$prefix/homeworks/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode != 200) {
        throw HomeworkException(_extractError(response));
      }
    });
  }
}