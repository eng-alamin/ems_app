class ApiConfig {
  // true করলে local, false করলে production
  static const bool isDevelopment = false;

  static const String _devUrl = 'http://localhost:8000/api';
  static const String _prodUrl = 'https://education.monarchysolutions.com/api';

  static const String baseUrl = isDevelopment ? _devUrl : _prodUrl;

  static Map<String, String> headers(String? token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}