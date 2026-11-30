import 'package:flutter/foundation.dart';
import 'package:myportfolio_mobile/services/api_client.dart';

class AuthState extends ChangeNotifier {
  AuthState(this._apiClient, {String? initialToken}) : _token = initialToken;
  final ApiClient _apiClient;
  String? _token;
  String? get token => _token;
  bool get isLoggedIn => _token != null;

  void clearToken() {
    _token = null;
    notifyListeners();
  }

  Future<void> login(String username, String password) async {
    _token = await _apiClient.obtainToken(username, password);
    notifyListeners();
  }

  Future<void> logout() async {
    final token = _token;
    try {
      if (token != null) await _apiClient.logout(token: token);
    } finally {
      _token = null;
      notifyListeners();
    }
  }
}
