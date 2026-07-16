import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../config/api_config.dart';
import '../../models/employee/employee_model.dart';
import '../auth_service.dart';
import '../api_route_helper.dart';

/// Custom exception so the UI layer always gets a real, specific message
/// instead of a generic hardcoded string.
class EmployeeException implements Exception {
  final String message;
  EmployeeException(this.message);

  @override
  String toString() => message;
}

class EmployeeService {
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
  /// human-readable EmployeeException instead of a generic caught error.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on SocketException {
      throw EmployeeException('Internet connection nei, check kore abar try koro');
    } on http.ClientException {
      throw EmployeeException('Network error, abar try koro');
    } on FormatException {
      throw EmployeeException('Server theke bhul format e data eshece');
    } on EmployeeException {
      rethrow;
    } catch (e) {
      throw EmployeeException('Kichu ekta bhul hoyeche: $e');
    }
  }

  /// GET /employee/form-data — Add/Edit form-er dropdown (departments + designations)
  Future<EmployeeFormDataModel> getFormData() {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/employee/form-data'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return EmployeeFormDataModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw EmployeeException(_extractError(response));
    });
  }

  Future<List<EmployeeModel>> getEmployees({String search = ''}) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final uri = Uri.parse('$prefix/employee').replace(
        queryParameters: search.isEmpty ? null : {'search': search},
      );

      final response = await http.get(uri, headers: ApiConfig.headers(token));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List employees = data['data'] ?? [];
        return employees
            .map((e) => EmployeeModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      throw EmployeeException(_extractError(response));
    });
  }

  Future<EmployeeModel> getEmployee(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.get(
        Uri.parse('$prefix/employee/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return EmployeeModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw EmployeeException(_extractError(response));
    });
  }

  /// POST /employee (multipart/form-data — photo_upload optional file)
  Future<EmployeeModel> createEmployee(
    EmployeeModel employee, {
    String? password,
    File? photoFile,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final request = http.MultipartRequest('POST', Uri.parse('$prefix/employee'));
      request.headers.addAll(ApiConfig.headers(token, isMultipart: true));
      request.fields.addAll(employee.toFormFields(password: password));

      if (photoFile != null) {
        request.files.add(await http.MultipartFile.fromPath('photo_upload', photoFile.path));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        return EmployeeModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw EmployeeException(_extractError(response));
    });
  }

  /// POST /employee/{id} with _method=PUT override (multipart request e PUT body support kore na)
  Future<EmployeeModel> updateEmployee(
    int id,
    EmployeeModel employee, {
    String? password,
    File? photoFile,
  }) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final request = http.MultipartRequest('POST', Uri.parse('$prefix/employee/$id'));
      request.headers.addAll(ApiConfig.headers(token, isMultipart: true));
      request.fields.addAll(employee.toFormFields(password: password));
      request.fields['_method'] = 'PUT';

      if (photoFile != null) {
        request.files.add(await http.MultipartFile.fromPath('photo_upload', photoFile.path));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return EmployeeModel.fromJson(data['data'] as Map<String, dynamic>);
      }

      throw EmployeeException(_extractError(response));
    });
  }

  Future<void> deleteEmployee(int id) {
    return _guard(() async {
      final token = await _authService.getToken();
      final prefix = await ApiRouteHelper.rolePrefix();

      final response = await http.delete(
        Uri.parse('$prefix/employee/$id'),
        headers: ApiConfig.headers(token),
      );

      if (response.statusCode != 200) {
        throw EmployeeException(_extractError(response));
      }
    });
  }
}