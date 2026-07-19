class ApiConfig {
  // true = Local, false = Production
  static const bool isDevelopment = false;

  static const String _devUrl = 'http://localhost:8000/api';
  static const String _prodUrl = 'https://education.monarchysolutions.com/api';

  static const String baseUrl = isDevelopment ? _devUrl : _prodUrl;

  static String get storageBaseUrl {
    const apiSuffix = '/api';
    if (baseUrl.endsWith(apiSuffix)) {
      return baseUrl.substring(0, baseUrl.length - apiSuffix.length);
    }
    return baseUrl;
  }

  static Map<String, String> headers(
    String? token, {
    bool isMultipart = false,
  }) {
    final headers = <String, String>{
      'Accept': 'application/json',
    };

    if (!isMultipart) {
      headers['Content-Type'] = 'application/json';
    }

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }
}