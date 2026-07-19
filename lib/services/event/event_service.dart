import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/event/event_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

class EventException implements Exception {
  final String message;
  EventException(this.message);

  @override
  String toString() => message;
}

class EventService {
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
    } on EventException {
      rethrow;
    } catch (e) {
      throw EventException('Kichu ekta bhul hoyeche: $e');
    }
  }

  Future<String> _requireToken() async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw EventException('Session expire hoye geche. Abar login koro.');
    }
    return token;
  }

  Future<EventPaginatedResult> getEvents({
    String search = '',
    int page = 1,
    int perPage = 20,
  }) {
    return _guard(() async {
      final token = await _requireToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/events').replace(queryParameters: {
        if (search.isNotEmpty) 'search': search,
        'page': page.toString(),
        'per_page': perPage.toString(),
      });

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List rawList = data['data'] ?? [];
        final meta = data['meta'] as Map<String, dynamic>? ?? {};

        return EventPaginatedResult(
          events: rawList.whereType<Map<String, dynamic>>().map(EventModel.fromJson).toList(),
          currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
          lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
          total: (meta['total'] as num?)?.toInt() ?? 0,
        );
      }

      throw EventException(_extractError(response));
    });
  }

  Future<EventModel> getEvent(int id) {
    return _guard(() async {
      final token = await _requireToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/events/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return EventModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw EventException(_extractError(response));
    });
  }

  Future<EventFormData> getFormData() {
    return _guard(() async {
      final token = await _requireToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/events/form-data'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return EventFormData.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw EventException(_extractError(response));
    });
  }

  Map<String, String> _buildFields({
    required String title,
    required bool isHoliday,
    required int eventTypeId,
    required String audience,
    required String dateFrom,
    String? dateTo,
    String? description,
    required bool showWebsite,
    required List<SelectedClassItem> selectedClasses,
    required List<SelectedSectionItem> selectedSections,
  }) {
    return {
      'title': title,
      'is_holiday': isHoliday ? '1' : '0',
      'event_type_id': eventTypeId.toString(),
      'audience': audience,
      'date_from': dateFrom,
      if (dateTo != null) 'date_to': dateTo,
      if (description != null) 'description': description,
      'show_website': showWebsite ? '1' : '0',
      if (audience == 'class')
        'selected_classes': jsonEncode(selectedClasses.map((c) => c.toJson()).toList()),
      if (audience == 'section')
        'selected_sections': jsonEncode(selectedSections.map((s) => s.toJson()).toList()),
    };
  }

  Future<EventModel> _sendMultipart({
    required String method,
    required Uri uri,
    required String token,
    required Map<String, String> fields,
    File? image,
  }) async {
    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll(ApiConfig.headers(token)..remove('Content-Type'));
    request.fields.addAll(fields);

    // Laravel-e multipart diye PUT direct pathano jay na, tai
    // method-spoofing use kora hocche.
    if (method == 'PUT') {
      request.fields['_method'] = 'PUT';
    }

    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return EventModel.fromJson(data['data'] as Map<String, dynamic>);
    }

    throw EventException(_extractError(response));
  }

  Future<EventModel> createEvent({
    required String title,
    required bool isHoliday,
    required int eventTypeId,
    required String audience,
    required String dateFrom,
    String? dateTo,
    String? description,
    required bool showWebsite,
    File? image,
    List<SelectedClassItem> selectedClasses = const [],
    List<SelectedSectionItem> selectedSections = const [],
  }) {
    return _guard(() async {
      final token = await _requireToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final fields = _buildFields(
        title: title,
        isHoliday: isHoliday,
        eventTypeId: eventTypeId,
        audience: audience,
        dateFrom: dateFrom,
        dateTo: dateTo,
        description: description,
        showWebsite: showWebsite,
        selectedClasses: selectedClasses,
        selectedSections: selectedSections,
      );

      return _sendMultipart(
        method: 'POST',
        uri: Uri.parse('$prefix/events'),
        token: token,
        fields: fields,
        image: image,
      );
    });
  }

  Future<EventModel> updateEvent({
    required int id,
    required String title,
    required bool isHoliday,
    required int eventTypeId,
    required String audience,
    required String dateFrom,
    String? dateTo,
    String? description,
    required bool showWebsite,
    File? image,
    List<SelectedClassItem> selectedClasses = const [],
    List<SelectedSectionItem> selectedSections = const [],
  }) {
    return _guard(() async {
      final token = await _requireToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final fields = _buildFields(
        title: title,
        isHoliday: isHoliday,
        eventTypeId: eventTypeId,
        audience: audience,
        dateFrom: dateFrom,
        dateTo: dateTo,
        description: description,
        showWebsite: showWebsite,
        selectedClasses: selectedClasses,
        selectedSections: selectedSections,
      );

      return _sendMultipart(
        method: 'PUT',
        uri: Uri.parse('$prefix/events/$id'),
        token: token,
        fields: fields,
        image: image,
      );
    });
  }

  Future<void> deleteEvent(int id) {
    return _guard(() async {
      final token = await _requireToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.delete(
        Uri.parse('$prefix/events/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode != 200) {
        throw EventException(_extractError(response));
      }
    });
  }
}