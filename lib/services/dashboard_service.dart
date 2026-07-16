import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/dashboard_stats_model.dart';
import 'auth_service.dart';
import 'api_route_helper.dart';

/// Dashboard API theke data anar jonno service.
/// Loading/Empty/Error/Success — protyekta state UI te properly
/// dekhano jay emonvabe exception design kora hoyeche.
class DashboardService {
  final AuthService _authService = AuthService();

  static const Duration _timeoutDuration = Duration(seconds: 15);

  Future<DashboardStats> getStats() async {
    // ── Token check ──────────────────────────────────────────────
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw DashboardException(
        'Apni login noi, please abar login korun',
        isAuthError: true,
      );
    }

    final prefix = await ApiRouteHelper.rolePrefix();

    try {
      final response = await http
          .get(
            Uri.parse('$prefix/dashboard'),
            headers: ApiConfig.headers(token),
          )
          .timeout(_timeoutDuration);

      // ── Success ────────────────────────────────────────────────
      if (response.statusCode == 200) {
        final decoded = _safeDecode(response.body);
        return DashboardStats.fromJson(decoded);
      }

      // ── Auth expired ───────────────────────────────────────────
      if (response.statusCode == 401) {
        throw DashboardException(
          'Session shesh hoye geche, abar login korun',
          isAuthError: true,
        );
      }

      // ── Other server errors ────────────────────────────────────
      throw DashboardException(_extractError(response));
    } on DashboardException {
      rethrow;
    } on SocketException {
      throw DashboardException(
        'Internet connection nei, connection check kore abar try korun',
      );
    } on TimeoutException {
      throw DashboardException(
        'Server response dite deri korche, abar try korun',
      );
    } on FormatException {
      throw DashboardException(
        'Server theke bhul data eshece, please abar try korun',
      );
    } catch (e) {
      throw DashboardException('Kichu ekta bhul hoyeche: ${e.toString()}');
    }
  }

  Map<String, dynamic> _safeDecode(String body) {
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const FormatException('Invalid response format');
  }

  String _extractError(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
    } catch (_) {
      // body JSON na hole ignore kore generic message pathabo
    }
    return 'Kichu ekta bhul hoyeche (${response.statusCode})';
  }
}

/// Dashboard-specific exception — UI layer e error type onujayi
/// alada message/action dekhanor jonno (jemon: isAuthError hole
/// logout kore login screen e pathano jete pare)
class DashboardException implements Exception {
  final String message;
  final bool isAuthError;

  DashboardException(this.message, {this.isAuthError = false});

  @override
  String toString() => message;
}