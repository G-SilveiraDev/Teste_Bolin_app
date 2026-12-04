import 'package:bolin_core/bolin_core.dart';

import 'api_client.dart';

/// [AuthRepository] que fala com o servidor do Bolin.
/// A sessão vive em memória: recarregar a página exige novo login.
class HttpAuthRepository implements AuthRepository {
  final ApiClient _api;
  AppUser? _currentUser;

  HttpAuthRepository(this._api);

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    final json = await _api.post('/api/auth/login', {
      'email': email.trim(),
      'password': password,
    });
    return _startSession(json);
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final json = await _api.post('/api/auth/signup', {
      'name': name.trim(),
      'email': email.trim(),
      'password': password,
    });
    return _startSession(json);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await _api.post('/api/auth/password-reset', {'email': email.trim()});
  }

  @override
  Future<void> signOut() async {
    try {
      if (_api.token != null) await _api.post('/api/auth/logout');
    } on AppException {
      // Sair localmente mesmo se o servidor não responder.
    } finally {
      _api.token = null;
      _currentUser = null;
    }
  }

  AppUser _startSession(dynamic json) {
    final map = json as Map<String, dynamic>;
    _api.token = map['token'] as String;
    return _currentUser =
        AppUser.fromJson(map['user'] as Map<String, dynamic>);
  }
}
