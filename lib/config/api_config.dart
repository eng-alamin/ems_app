class ApiConfig {
  // true = Local, false = Production
  static const bool isDevelopment = false;

  static const String _devUrl = 'http://localhost:8000/api';
  static const String _prodUrl = 'https://education.monarchysolutions.com/api';

  static const String baseUrl = isDevelopment ? _devUrl : _prodUrl;

  static Map<String, String> headers(
    String? token, {
    bool isMultipart = false,
  }) {
    final headers = <String, String>{
      'Accept': 'application/json',
    };

    // Multipart request হলে Content-Type সেট করা যাবে না।
    // http.MultipartRequest নিজেই এটি সেট করে।
    if (!isMultipart) {
      headers['Content-Type'] = 'application/json';
    }

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }
}