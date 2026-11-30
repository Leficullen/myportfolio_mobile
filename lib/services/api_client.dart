import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:myportfolio_mobile/config.dart';
import 'package:myportfolio_mobile/models/project.dart';
import 'package:myportfolio_mobile/models/experience.dart';

class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);
  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode)';
}

class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;
  String? _sessionId;
  String? _csrfToken;

  bool get hasSession => _sessionId != null;
  Uri _uri(String path) =>
      Uri.parse('${baseUrl.replaceFirst(RegExp(r'/$'), '')}$path');

  Future<List<Project>> getProjects() async {
    final response = await _client.get(
      _uri('/api/v1/projects/'),
      headers: const {'Accept': 'application/json'},
    );
    _ensureSuccess(response);
    return (jsonDecode(response.body) as List<dynamic>)
        .map((item) => Project.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Project> createProject(
    Project project, {
    required String token,
  }) async {
    final response = await _client.post(
      _uri('/api/v1/projects/'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Token $token',
      },
      body: jsonEncode(project.toJson()),
    );
    _ensureSuccess(response);
    return Project.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<List<Experience>> getExperiences() async {
    final response = await _client.get(
      _uri('/api/v1/experiences/'),
      headers: const {'Accept': 'application/json'},
    );
    _ensureSuccess(response);
    return (jsonDecode(response.body) as List<dynamic>)
        .map((item) => Experience.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Experience> createExperience(Experience experience) async {
    final response = await _client.post(
      _uri('/api/v1/experiences/'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'Cookie': 'sessionid=$_sessionId; csrftoken=$_csrfToken',
        'X-CSRFToken': _csrfToken ?? '',
        'Referer': _uri('/').toString(),
      },
      body: jsonEncode(experience.toJson()),
    );
    _ensureSuccess(response);
    return Experience.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  String? _cookie(http.BaseResponse response, String name) {
    final header = response.headers['set-cookie'];
    if (header == null) return null;
    return RegExp('(?:^|[,;]\\s*)${RegExp.escape(name)}=([^;,]*)')
        .firstMatch(header)
        ?.group(1);
  }

  Future<void> loginSession(String username, String password) async {
    final loginUri = _uri('/login/');
    final page = await _client.get(loginUri);
    _ensureSuccess(page);
    final csrf = _cookie(page, 'csrftoken');
    if (csrf == null) throw const ApiException(0, 'CSRF cookie not received');

    final request = http.Request('POST', loginUri)
      ..followRedirects = false
      ..headers.addAll({
        'Cookie': 'csrftoken=$csrf',
        'Referer': loginUri.toString(),
        'Content-Type': 'application/x-www-form-urlencoded',
      })
      ..bodyFields = {
        'username': username,
        'password': password,
        'csrfmiddlewaretoken': csrf,
      };
    final response = await _client.send(request);
    await response.stream.drain<void>();
    final session = _cookie(response, 'sessionid');
    if (response.statusCode != 302 || session == null || session.isEmpty) {
      throw ApiException(response.statusCode, 'Session login failed');
    }
    _sessionId = session;
    _csrfToken = _cookie(response, 'csrftoken') ?? csrf;
  }

  Future<void> logoutSession() async {
    final session = _sessionId;
    final csrf = _csrfToken;
    _sessionId = null;
    _csrfToken = null;
    if (session == null) return;
    await _client.get(
      _uri('/logout/'),
      headers: {'Cookie': 'sessionid=$session; csrftoken=$csrf'},
    );
  }

  Future<String> obtainToken(String username, String password) async {
    final response = await _client.post(
      _uri('/api/v1/auth/token/'),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode({'username': username, 'password': password}),
    );
    _ensureSuccess(response);
    return (jsonDecode(response.body) as Map<String, dynamic>)['token']
        as String;
  }

  Future<void> logout({required String token}) async {
    final response = await _client.post(
      _uri('/api/v1/auth/logout/'),
      headers: {'Accept': 'application/json', 'Authorization': 'Token $token'},
    );
    _ensureSuccess(response);
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }
  }

  void close() => _client.close();
}
