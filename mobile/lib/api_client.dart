import 'dart:convert';
import 'package:http/http.dart' as http;

/// HTTP bridge between the Flutter client and CyberX Pro backend.
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const String _configuredUrl = String.fromEnvironment('CYBERX_API_BASE_URL');
  static bool get isConfiguredGlobally => _configuredUrl.trim().isNotEmpty;
  bool get isConfigured => isConfiguredGlobally;
  String get baseUrl => _configuredUrl.trim().replaceFirst(RegExp(r'/+$'), '');

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<bool> health() async {
    final response = await _client.get(_uri('/health')).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) throw ApiException('Health check returned ${response.statusCode}');
    return (jsonDecode(response.body) as Map<String, dynamic>)['status'] == 'ok';
  }

  Future<List<Map<String, dynamic>>> fetchModules() async {
    final response = await _client.get(_uri('/api/modules')).timeout(const Duration(seconds: 10));
    final body = _decode(response);
    return (body['modules'] as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> fetchAuthorizations() async {
    final response = await _client.get(_uri('/api/authorizations')).timeout(const Duration(seconds: 10));
    final body = _decode(response);
    return (body['authorizations'] as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createAuthorization(Map<String, dynamic> payload) async {
    final response = await _client.post(
      _uri('/api/authorizations'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode(payload),
    ).timeout(const Duration(seconds: 10));
    final body = _decode(response);
    return body['authorization'] as Map<String, dynamic>;
  }

  Map<String, dynamic> _decode(http.Response response) {
    final decoded = jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded is Map<String, dynamic> ? decoded['error'] : null;
      throw ApiException(message?.toString() ?? 'HTTP ${response.statusCode}');
    }
    return decoded as Map<String, dynamic>;
  }
}

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}
