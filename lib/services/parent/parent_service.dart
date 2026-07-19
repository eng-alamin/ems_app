import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/parent/parent_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

class ParentException implements Exception {
  final String message;
  ParentException(this.message);

  @override
  String toString() => message;
}

class ParentService {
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
      throw ParentException('Internet connection nei, check kore abar try koro');
    } on http.ClientException {
      throw ParentException('Network error, abar try koro');
    } on FormatException {
      throw ParentException('Server theke bhul format e data eshece');
    } on ParentException {
      rethrow;
    } catch (e) {
      throw ParentException('Kichu ekta bhul hoyeche: $e');
    }
  }

  Future<ParentPaginatedResult> getParents({
    String search = '',
    int page = 1,
    int perPage = 20,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/parents').replace(queryParameters: {
        if (search.isNotEmpty) 'search': search,
        'page': page.toString(),
        'per_page': perPage.toString(),
      });

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List rawList = data['data'] ?? [];
        final meta = data['meta'] as Map<String, dynamic>? ?? {};

        return ParentPaginatedResult(
          parents: rawList
              .whereType<Map<String, dynamic>>()
              .map(ParentModel.fromJson)
              .toList(),
          currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
          lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
          total: (meta['total'] as num?)?.toInt() ?? 0,
        );
      }

      throw ParentException(_extractError(response));
    });
  }

  Future<ParentModel> getParent(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/parents/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ParentModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw ParentException(_extractError(response));
    });
  }

  Future<void> createParent({
    required String name,
    String? relation,
    String? fatherName,
    String? motherName,
    String? occupation,
    String? income,
    String? education,
    required String mobile,
    String? email,
    String? address,
    required String username,
    String? password,
    File? photoFile,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$prefix/parents'),
      );
      request.headers.addAll(ApiConfig.headers(token, isMultipart: true));

      request.fields.addAll(_buildFields(
        name: name,
        relation: relation,
        fatherName: fatherName,
        motherName: motherName,
        occupation: occupation,
        income: income,
        education: education,
        mobile: mobile,
        email: email,
        address: address,
        username: username,
        password: password,
      ));

      if (photoFile != null) {
        request.files.add(await http.MultipartFile.fromPath('photo', photoFile.path));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw ParentException(_extractError(response));
      }
    });
  }

  Future<void> updateParent({
    required int id,
    required String name,
    String? relation,
    String? fatherName,
    String? motherName,
    String? occupation,
    String? income,
    String? education,
    required String mobile,
    String? email,
    String? address,
    required String username,
    String? password,
    File? photoFile,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      // Laravel-এ multipart file update reliably পাঠাতে হলে POST + _method=PUT ব্যবহার করতে হয়,
      // কারণ PHP raw PUT body-তে multipart file parse করে না।
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$prefix/parents/$id'),
      );
      request.headers.addAll(ApiConfig.headers(token, isMultipart: true));
      request.fields['_method'] = 'PUT';

      request.fields.addAll(_buildFields(
        name: name,
        relation: relation,
        fatherName: fatherName,
        motherName: motherName,
        occupation: occupation,
        income: income,
        education: education,
        mobile: mobile,
        email: email,
        address: address,
        username: username,
        password: password,
      ));

      if (photoFile != null) {
        request.files.add(await http.MultipartFile.fromPath('photo', photoFile.path));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        throw ParentException(_extractError(response));
      }
    });
  }

  Future<void> deleteParent(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.delete(
        Uri.parse('$prefix/parents/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode != 200) {
        throw ParentException(_extractError(response));
      }
    });
  }

  Map<String, String> _buildFields({
    required String name,
    String? relation,
    String? fatherName,
    String? motherName,
    String? occupation,
    String? income,
    String? education,
    required String mobile,
    String? email,
    String? address,
    required String username,
    String? password,
  }) {
    final fields = <String, String>{
      'name': name,
      'mobile': mobile,
      'username': username,
    };
    if (relation != null && relation.isNotEmpty) fields['relation'] = relation;
    if (fatherName != null && fatherName.isNotEmpty) fields['father_name'] = fatherName;
    if (motherName != null && motherName.isNotEmpty) fields['mother_name'] = motherName;
    if (occupation != null && occupation.isNotEmpty) fields['occupation'] = occupation;
    if (income != null && income.isNotEmpty) fields['income'] = income;
    if (education != null && education.isNotEmpty) fields['education'] = education;
    if (email != null && email.isNotEmpty) fields['email'] = email;
    if (address != null && address.isNotEmpty) fields['address'] = address;
    if (password != null && password.isNotEmpty) fields['password'] = password;
    return fields;
  }
}