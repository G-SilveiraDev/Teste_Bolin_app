import 'dart:convert';
import 'dart:math';

/// Sessões em memória: token opaco -> id do usuário.
/// São perdidas quando o servidor reinicia.
class SessionStore {
  final Map<String, String> _sessions = {};
  final Random _random = Random.secure();

  String create(String userId) {
    final bytes = List<int>.generate(32, (_) => _random.nextInt(256));
    final token = base64Url.encode(bytes).replaceAll('=', '');
    _sessions[token] = userId;
    return token;
  }

  String? userIdFor(String token) => _sessions[token];

  void revoke(String token) => _sessions.remove(token);
}
