import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';

class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  // Normalize endpoint to match backend routing
  String _normalizeEndpoint(String endpoint) {
    if (endpoint.isEmpty) return endpoint;
    final parts = endpoint.split('?');
    String path = parts[0];
    final String? query = parts.length > 1 ? parts[1] : null;

    const requireTrailingSlash = [
      '/web/reviews',
      '/web/buy-guide',
      '/web/orders',
      '/web/addresses',
      '/web/palettes',
      '/web/wishlist',
      '/web/cart',
    ];

    const requireNoTrailingSlash = [
      '/web/catalog/products',
      '/web/catalog/search',
      '/web/catalog/categories',
      '/web/catalog/car-brands',
      '/web/customer-results',
      '/web/profile/me',
    ];

    if (requireTrailingSlash.any((p) => path == p)) {
      path = '$path/';
    } else if (requireNoTrailingSlash.any((p) => path == '$p/')) {
      path = path.substring(0, path.length - 1);
    }

    return query != null ? '$path?$query' : path;
  }

  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.keyAccessToken);

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  Future<dynamic> get(String endpoint) async {
    final normalized = _normalizeEndpoint(endpoint);
    final url = '${AppConstants.baseApiUrl}$normalized';
    final headers = await _getHeaders();

    final response = await _client.get(Uri.parse(url), headers: headers);
    return _processResponse(response);
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    final normalized = _normalizeEndpoint(endpoint);
    final url = '${AppConstants.baseApiUrl}$normalized';
    final headers = await _getHeaders();

    final response = await _client.post(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(body),
    );
    return _processResponse(response);
  }

  Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    final normalized = _normalizeEndpoint(endpoint);
    final url = '${AppConstants.baseApiUrl}$normalized';
    final headers = await _getHeaders();

    final response = await _client.put(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(body),
    );
    return _processResponse(response);
  }

  Future<dynamic> delete(String endpoint) async {
    final normalized = _normalizeEndpoint(endpoint);
    final url = '${AppConstants.baseApiUrl}$normalized';
    final headers = await _getHeaders();

    final response = await _client.delete(Uri.parse(url), headers: headers);
    return _processResponse(response);
  }

  dynamic _processResponse(http.Response response) {
    final statusCode = response.statusCode;
    if (statusCode >= 200 && statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(utf8.decode(response.bodyBytes));
    } else {
      String errorMessage = 'Request failed with status: $statusCode';
      try {
        final errJson = jsonDecode(utf8.decode(response.bodyBytes));
        if (errJson is Map && errJson.containsKey('detail')) {
          errorMessage = errJson['detail'].toString();
        }
      } catch (_) {}
      throw Exception(errorMessage);
    }
  }
}
