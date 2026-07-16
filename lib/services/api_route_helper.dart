import '../config/api_config.dart';
import 'auth_service.dart';

/// Role অনুযায়ী dynamic API URL prefix বানায়।
/// Example: role = 'admin' hole -> 'http://localhost:8000/api/admin'
/// Future e teacher/student/parent hole -> '.../teacher', '.../student' etc.
class ApiRouteHelper {
  ApiRouteHelper._();

  static final AuthService _authService = AuthService();

  static Future<String> rolePrefix() async {
    final role = await _authService.getRole();

    if (role == null || role.isEmpty) {
      throw Exception('Role paoa jayni, abar login koro.');
    }

    return '${ApiConfig.baseUrl}/$role';
  }
}
