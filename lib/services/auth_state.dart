import 'package:flutter/foundation.dart';
import 'package:myportfolio_mobile/services/api_client.dart';

class AuthState extends ChangeNotifier {
  AuthState(this._apiClient, {String? initialToken}) : _token = initialToken;
  final ApiClient _apiClient;
  String? _token;
  String? get token => _token;
  bool get isLoggedIn => _token != null || hasSession;
  bool get hasSession => _apiClient.hasSession;

  Future<void> loginSession(String username, String password) async {
    await _apiClient.loginSession(username, password);
    notifyListeners();
  }

  Future<void> login(String username, String password) async {
    _token = await _apiClient.obtainToken(username, password);
    notifyListeners();
  }

  Future<void> logout() async {
    final token = _token;
    try {
      await _apiClient.logoutSession();
      if (token != null) await _apiClient.logout(token: token);
    } finally {
      _token = null;
      notifyListeners();
    }
  }
}
