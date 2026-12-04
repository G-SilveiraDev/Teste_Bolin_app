import 'package:bolin_core/bolin_core.dart';
import '../core/base_view_model.dart';

/// Login, cadastro e recuperação de senha.
class AuthViewModel extends BaseViewModel {
  final AuthRepository _repository;

  AuthViewModel(this._repository);

  String _name = '';
  String _email = '';
  String _password = '';
  bool _submitted = false;
  bool _isSubmitting = false;
  String? _formError;
  bool _resetSent = false;

  bool get isSubmitting => _isSubmitting;
  String? get formError => _formError;
  bool get resetSent => _resetSent;
  AppUser? get currentUser => _repository.currentUser;

  String? get nameError => _submitted ? Validators.name(_name) : null;
  String? get emailError => _submitted ? Validators.email(_email) : null;
  String? get passwordError =>
      _submitted ? Validators.password(_password) : null;

  void setName(String value) => _update(() => _name = value);
  void setEmail(String value) => _update(() => _email = value);
  void setPassword(String value) => _update(() => _password = value);

  void _update(void Function() change) {
    change();
    _formError = null;
    notify();
  }

  Future<bool> signIn() {
    return _submit(
      isValid: () =>
          Validators.email(_email) == null &&
          Validators.password(_password) == null,
      action: () => _repository.signIn(email: _email, password: _password),
    );
  }

  Future<bool> signUp() {
    return _submit(
      isValid: () =>
          Validators.name(_name) == null &&
          Validators.email(_email) == null &&
          Validators.password(_password) == null,
      action: () => _repository.signUp(
        name: _name,
        email: _email,
        password: _password,
      ),
    );
  }

  Future<bool> sendPasswordReset() async {
    final ok = await _submit(
      isValid: () => Validators.email(_email) == null,
      action: () => _repository.sendPasswordReset(_email),
    );
    _resetSent = ok;
    notify();
    return ok;
  }

  void signInWithGoogle() {
    _formError = 'Entrar com Google estará disponível em breve.';
    notify();
  }

  Future<void> signOut() => _repository.signOut();

  Future<bool> _submit({
    required bool Function() isValid,
    required Future<void> Function() action,
  }) async {
    if (_isSubmitting) return false;
    _submitted = true;
    _formError = null;
    if (!isValid()) {
      notify();
      return false;
    }

    _isSubmitting = true;
    notify();
    try {
      await action();
      return true;
    } catch (e) {
      _formError = AppException.from(e).message;
      return false;
    } finally {
      _isSubmitting = false;
      notify();
    }
  }
}
