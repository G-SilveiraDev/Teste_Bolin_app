import '../core/app_exception.dart';
import '../models/app_user.dart';

abstract class AuthRepository {
  AppUser? get currentUser;

  Future<AppUser> signIn({
    required String email,
    required String password,
  });

  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();
}

/// Implementação em memória com latência simulada.
/// Substituir por uma implementação HTTP mantendo o contrato.
class InMemoryAuthRepository implements AuthRepository {
  final Duration latency;
  final Map<String, _Account> _accounts;
  AppUser? _currentUser;
  int _sequence = 100;

  InMemoryAuthRepository._(this._accounts, this.latency);

  factory InMemoryAuthRepository({
    Duration latency = const Duration(milliseconds: 600),
    List<AppUser> users = const [],
    String defaultPassword = '123456',
  }) {
    final accounts = <String, _Account>{
      for (final u in users)
        u.email.toLowerCase(): _Account(u, defaultPassword),
    };
    return InMemoryAuthRepository._(accounts, latency);
  }

  @override
  AppUser? get currentUser => _currentUser;

  /// Busca por id (usado pelo servidor para resolver a sessão).
  AppUser? userById(String id) {
    for (final account in _accounts.values) {
      if (account.user.id == id) return account.user;
    }
    return null;
  }

  int get userCount => _accounts.length;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    final account = _accounts[email.trim().toLowerCase()];
    if (account == null || account.password != password) {
      throw AppException.unauthorized('E-mail ou senha incorretos.');
    }
    return _currentUser = account.user;
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    final key = email.trim().toLowerCase();
    if (_accounts.containsKey(key)) {
      throw AppException.validation('Já existe uma conta com este e-mail.');
    }
    final user = AppUser(
      id: 'u${_sequence++}',
      name: name.trim(),
      email: email.trim(),
    );
    _accounts[key] = _Account(user, password);
    return _currentUser = user;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(latency);
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }
}

class _Account {
  final AppUser user;
  final String password;

  const _Account(this.user, this.password);
}
