import 'package:bolin_core/bolin_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// [AuthRepository] com Firebase Authentication (e-mail e senha).
/// O nome do usuário fica no `displayName` da conta Firebase.
class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth;
  AppUser? _currentUser;

  FirebaseAuthRepository(this._auth);

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _currentUser = _toAppUser(credential.user!);
    });
  }

  @override
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
  }) {
    return _guard(() async {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user!;
      await user.updateDisplayName(name.trim());
      return _currentUser = AppUser(
        id: user.uid,
        name: name.trim(),
        email: user.email ?? email.trim(),
      );
    });
  }

  @override
  Future<void> sendPasswordReset(String email) {
    return _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } finally {
      _currentUser = null;
    }
  }

  AppUser _toAppUser(User user) {
    final email = user.email ?? '';
    final name = (user.displayName ?? '').trim();
    return AppUser(
      id: user.uid,
      name: name.isNotEmpty ? name : email.split('@').first,
      email: email,
    );
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw _map(e);
    }
  }

  AppException _map(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'invalid-login-credentials':
      case 'wrong-password':
      case 'user-not-found':
        return AppException.unauthorized('E-mail ou senha incorretos.');
      case 'invalid-email':
        return AppException.validation('E-mail inválido.');
      case 'email-already-in-use':
        return AppException.validation('Já existe uma conta com este e-mail.');
      case 'weak-password':
        return AppException.validation(
          'Senha fraca. Use ao menos 6 caracteres.',
        );
      case 'user-disabled':
        return AppException.unauthorized('Esta conta foi desativada.');
      case 'too-many-requests':
        return AppException.service(
          'Muitas tentativas. Aguarde alguns minutos e tente novamente.',
        );
      case 'network-request-failed':
        return AppException.noConnection();
      default:
        return AppException.service();
    }
  }
}
